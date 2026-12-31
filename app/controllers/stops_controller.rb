# frozen_string_literal: true

class StopsController < ApplicationController
  include TripScoped

  def create
    stop = @itinerary.stops.build(stop_params)
    stop.place = place_for(stop)
    stop.title = nil if stop.place
    save(stop)
  end

  def update
    stop = @itinerary.stops.find(params[:id])
    stop.assign_attributes(stop_params)
    save(stop)
  end

  def destroy
    @itinerary.stops.find(params[:id]).destroy!
    return_to_trip
  end

  private

  def stop_params = params.require(:stop).permit(:day, :title, :starts_at, :note)

  # Typing the name of a saved place schedules that place.
  def place_for(stop)
    id = params.dig(:stop, :place_id)
    id.present? ? @itinerary.places.find(id) : @itinerary.places.find_by(name: stop.title)
  end

  def save(stop)
    return_to_trip(error: (stop.errors.full_messages.to_sentence unless stop.save))
  end
end
