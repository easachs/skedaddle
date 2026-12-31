# frozen_string_literal: true

# A place, with controls for scheduling, saving and removing it when it is on a trip someone can edit.
class PlaceCardComponent < ViewComponent::Base
  with_collection_parameter :place
  attr_reader :place, :itinerary, :days

  # days: place id => the day it is planned for
  def initialize(place:, itinerary: nil, days: {})
    super()
    @place = place
    @itinerary = itinerary
    @days = days
  end

  def day = days[place.id]
  def link = place.website || helpers.maps_search_url(place.name, place.address)
  def details = [place.categories, place.price].compact_blank.join(' · ')
end
