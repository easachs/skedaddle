# frozen_string_literal: true

class PlacesController < ApplicationController
  include TripScoped

  # Finds more places of one kind for the trip
  def create
    interest = Interest.find(params[:kind])
    @itinerary.find_places_later([interest.name]) if interest
    return_to_trip
  end

  def update
    place.update!(params.require(:place).permit(:favorited))
    return_to_trip
  end

  def destroy
    place.destroy!
    return_to_trip
  end

  private

  def place = @place ||= @itinerary.places.find(params[:id])
end
