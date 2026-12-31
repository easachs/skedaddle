# frozen_string_literal: true

# Owners can remove editors, and editors can remove themselves.
class MembershipsController < ApplicationController
  include TripScoped

  def destroy
    membership = @itinerary.memberships.find(params[:id])
    owner = @itinerary.user == current_user
    raise ActiveRecord::RecordNotFound unless owner || membership.user == current_user

    membership.destroy!
    owner ? return_to_trip : redirect_to(itineraries_path, status: :see_other)
  end
end
