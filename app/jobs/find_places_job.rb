# frozen_string_literal: true

class FindPlacesJob < ApplicationJob
  def perform(itinerary, kind, options = {})
    itinerary.add_places(PlaceFinder.call(kind, near: itinerary, **options))
  ensure
    itinerary.decrement!(:pending_searches, touch: true)
    itinerary.broadcast_refresh
  end
end
