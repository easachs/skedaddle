# frozen_string_literal: true

# For everything nested under a trip: loads it for its owner and editors, and returns to wherever they were.
module TripScoped
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
    before_action :set_itinerary
  end

  private

  def set_itinerary = @itinerary = current_user.trips.find(params[:itinerary_id])

  # Turbo morphs a redirect to the current URL in place, so the page updates without losing scroll or focus.
  def return_to_trip(error: nil)
    flash[:error] = error if error.present?
    redirect_back_or_to(@itinerary, allow_other_host: false, status: :see_other)
  end
end
