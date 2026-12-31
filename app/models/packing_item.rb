# frozen_string_literal: true

# == Schema Information
#
# Table name: packing_items
#
#  id           :bigint           not null, primary key
#  content      :string           not null
#  packed       :boolean          default(FALSE), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#
# Indexes
#
#  index_packing_items_on_itinerary_id  (itinerary_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#
class PackingItem < ApplicationRecord
  BASICS = ['ID or passport', 'Phone charger', 'Toiletries', 'Medication', 'Reusable water bottle'].freeze
  # Extras worth bringing, by the kinds of places on the trip
  EXTRAS = {
    %w[Beaches Lakes] => %w[Swimsuit Sunscreen Towel],
    %w[Skiing] => ['Thermal layers', 'Gloves', 'Ski goggles'],
    %w[Spas] => %w[Swimsuit],
    %w[Parks] => ['Walking shoes', 'Day pack', 'Rain jacket'],
    %w[Nightlife Comedy] => ['Something to go out in']
  }.freeze

  belongs_to :itinerary, touch: true
  validates :content, presence: true, length: { maximum: 100 }

  def self.suggestions_for(itinerary)
    kinds = itinerary.places.destinations.map(&:label).uniq
    extras = EXTRAS.select { |triggers, _| triggers.intersect?(kinds) }.values.flatten
    clothes = "Clothes for #{itinerary.length} #{'day'.pluralize(itinerary.length)}"

    ([clothes] + BASICS + extras).uniq - itinerary.packing_items.pluck(:content)
  end
end
