# frozen_string_literal: true

# == Schema Information
#
# Table name: stops
#
#  id           :bigint           not null, primary key
#  day          :integer          not null
#  generated    :boolean          default(FALSE), not null
#  note         :text
#  position     :integer          default(0), not null
#  starts_at    :time
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#  place_id     :bigint
#
# Indexes
#
#  index_stops_on_itinerary_id                       (itinerary_id)
#  index_stops_on_itinerary_id_and_day_and_position  (itinerary_id,day,position)
#  index_stops_on_place_id                           (place_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#  fk_rails_...  (place_id => places.id)
#
class Stop < ApplicationRecord
  belongs_to :itinerary, touch: true
  belongs_to :place, optional: true

  validates :title, presence: true, unless: :place
  validates :day, inclusion: { in: ->(stop) { 1..stop.itinerary.length } }, if: :itinerary

  before_create :go_last, if: -> { position.zero? }
  # Once someone edits a drafted stop it is theirs, and redrafting the plan leaves it alone.
  before_update :claim, if: -> { changed.intersect?(%w[day title note starts_at]) }

  def name = place&.name || title

  private

  def go_last = self.position = itinerary.stops.where(day:).maximum(:position).to_i + 1
  def claim = self.generated = false
end
