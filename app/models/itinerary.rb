# frozen_string_literal: true

# == Schema Information
#
# Table name: itineraries
#
#  id               :bigint           not null, primary key
#  city             :string
#  country          :string
#  end_date         :date
#  lat              :float
#  lon              :float
#  open_to_editors  :boolean          default(FALSE), not null
#  pending_searches :integer          default(0), not null
#  region           :string
#  search           :string
#  share_token      :string
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_itineraries_on_share_token  (share_token) UNIQUE
#  index_itineraries_on_user_id      (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Itinerary < ApplicationRecord
  MAX_DAYS = 30

  belongs_to :user
  has_many :places, dependent: :destroy
  has_many :stops, -> { order(:day, :position, :id) }, dependent: :destroy, inverse_of: :itinerary
  has_many :packing_items, -> { order(:id) }, dependent: :destroy, inverse_of: :itinerary
  has_many :summaries, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :editors, through: :memberships, source: :user

  # Everyone looking at a trip sees changes as they happen. Everything a trip owns touches it.
  broadcasts_refreshes

  validates :search, :city, :lat, :lon, :start_date, :end_date, presence: true
  validate :dates_are_plannable, if: -> { start_date && end_date && (start_date_changed? || end_date_changed?) }
  after_update :pull_in_stops, if: -> { saved_change_to_start_date? || saved_change_to_end_date? }

  scope :visible_to, lambda { |user|
    where(user:).or(where(id: Membership.where(user:).select(:itinerary_id)))
  }

  # The next trip first, then later ones, then past trips from newest to oldest
  scope :upcoming_first, lambda {
    order(Arel.sql('end_date < CURRENT_DATE'), Arel.sql('CASE WHEN end_date >= CURRENT_DATE THEN start_date END'),
          start_date: :desc, id: :desc)
  }

  def length = (end_date - start_date).to_i + 1
  def date_of(day) = start_date + (day - 1)
  def days_to_go = (start_date - Date.current).to_i

  def info = summaries.find(&:info?)
  def plan = summaries.find(&:plan?)

  def pins
    days = stops.where.not(place_id: nil).pluck(:place_id, :day).to_h
    places.select(&:mappable?).map do |place|
      place.slice(:id, :name, :address, :lat, :lon, :group).merge(day: days[place.id])
    end
  end

  # Finding places

  def find_places_later(kinds, **options)
    update_columns(pending_searches: pending_searches + kinds.size, updated_at: Time.current)
    kinds.each { |kind| FindPlacesJob.perform_later(self, kind, options) }
  end

  # Searches finish in seconds. If one was lost to a restart, do not wait for it forever.
  def finding_places? = pending_searches.positive? && updated_at > 1.minute.ago

  def add_places(candidates)
    with_lock do
      known = places.pluck(:name)
      candidates.uniq(&:name).reject { |place| known.include?(place.name) }
                .each { |place| place.update!(itinerary: self) }
    end
  end

  # Writing summaries

  def write_later(kind, author)
    return unless author.credit_left?

    summary = summaries.find_or_initialize_by(kind:)
    return summary if summary.writing?

    summary.update!(status: :pending, updated_at: Time.current)
    WriteSummaryJob.perform_later(summary, author)
    summary
  end

  # Scheduling

  # Someone else may have shortened the trip since this day was on screen, hence the clamp.
  def arrange_day(day, stop_ids)
    day = day.clamp(1, length)
    transaction do
      moving = stops.where(id: stop_ids).index_by { |stop| stop.id.to_s }
      stop_ids.each_with_index { |id, position| moving[id.to_s]&.update!(day:, position:) }
    end
  end

  # Sharing

  def shared? = share_token.present?
  def share! = update!(share_token: share_token || SecureRandom.urlsafe_base64(16))
  def unshare! = update!(share_token: nil, open_to_editors: false)

  def copy_for(new_owner)
    transaction do
      copy = dup
      copy.update!(user: new_owner, share_token: nil, open_to_editors: false, pending_searches: 0)
      twins = places.to_h { |place| [place.id, place.dup.tap { |twin| twin.update!(itinerary: copy) }] }
      stops.each { |stop| stop.dup.update!(itinerary: copy, place: twins[stop.place_id]) }
      summaries.select(&:ready?).each { |summary| summary.dup.update!(itinerary: copy) }
      copy
    end
  end

  private

  def dates_are_plannable
    errors.add(:end_date, :before_start) if end_date < start_date
    errors.add(:end_date, :too_long, count: MAX_DAYS) if length > MAX_DAYS
  end

  # Shortening a trip moves stranded stops to the last day rather than losing them.
  def pull_in_stops
    stops.where('day > ?', length).find_each { |stop| stop.update!(day: length) }
  end
end
