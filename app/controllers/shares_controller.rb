# frozen_string_literal: true

# Turns a trip's link on and off, and decides whether it lets people edit. Only the owner can.
class SharesController < ApplicationController
  include TripScoped

  def create
    @itinerary.share!
    return_to_trip
  end

  def update
    @itinerary.update!(open_to_editors: params[:open_to_editors] == '1')
    return_to_trip
  end

  def destroy
    @itinerary.unshare!
    return_to_trip
  end

  private

  def set_itinerary = @itinerary = current_user.itineraries.find(params[:itinerary_id])
end
