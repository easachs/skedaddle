# frozen_string_literal: true

# == Schema Information
#
# Table name: places
#
#  id           :bigint           not null, primary key
#  address      :string
#  categories   :string
#  description  :text
#  directions   :text
#  favorited    :boolean          default(FALSE), not null
#  group        :string
#  kind         :string
#  lat          :float
#  lon          :float
#  name         :string
#  phone        :string
#  price        :string
#  rating       :decimal(2, 1)
#  thumbnail    :string
#  url          :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#
# Indexes
#
#  index_places_on_itinerary_id  (itinerary_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#
class Place < ApplicationRecord
  GROUPS = %w[parks activities restaurants airports hospitals].freeze
  # Where you would go on purpose, as opposed to where you might end up
  DESTINATIONS = %w[parks activities restaurants].freeze

  belongs_to :itinerary, touch: true
  has_many :stops, dependent: :destroy

  validates :name, presence: true
  validates :group, inclusion: { in: GROUPS }

  scope :favorited, -> { where(favorited: true) }
  scope :destinations, -> { where(group: DESTINATIONS) }

  def mappable? = lat.present? && lon.present?
  def label = kind || group.titleize

  # Links come from third parties, so only ever hand out web addresses.
  def website = url.to_s.match?(%r{\Ahttps?://}i) ? url : nil
end
