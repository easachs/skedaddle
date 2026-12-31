# frozen_string_literal: true

# A trip as seen by anyone holding its link
class SharedTripsController < ApplicationController
  before_action :set_itinerary
  before_action :authenticate_user!, except: :show

  def show
    return redirect_to @itinerary if current_user&.trips&.exists?(@itinerary.id)

    store_location_for(:user, shared_trip_path(@itinerary.share_token)) unless current_user
  end

  def join
    raise ActiveRecord::RecordNotFound unless @itinerary.open_to_editors?

    @itinerary.memberships.find_or_create_by!(user: current_user) unless @itinerary.user == current_user
    redirect_to @itinerary, status: :see_other
  end

  def copy
    redirect_to @itinerary.copy_for(current_user), status: :see_other
  end

  private

  def set_itinerary = @itinerary = Itinerary.find_by!(share_token: params[:token])
end
