# frozen_string_literal: true

class ItinerariesController < ApplicationController
  include Searchable
  include Throttled

  before_action :authenticate_user!, except: :new
  before_action :set_search, only: %i[new create]
  throttle to: 60, within: 10.minutes, only: %i[new create]

  def index
    @itineraries = current_user.trips.upcoming_first.page(params[:page]).per(8)
  end

  def show
    @itinerary = current_user.trips.includes(:summaries, stops: :place).find(params[:id])

    respond_to do |format|
      format.html
      format.ics do
        send_data ItineraryCalendar.new(@itinerary).to_ics, filename: "#{@itinerary.city.parameterize}.ics"
      end
    end
  end

  # A preview of a trip. Signing in from here comes back here, search and all.
  def new
    store_location_for(:user, new_itinerary_path(@search.to_params)) unless current_user
  end

  def create
    return redirect_to(new_itinerary_path(@search.to_params), status: :see_other) unless @search.valid?
    unless current_user.credit_left?
      return redirect_with_message(message: 'no_credit', path: edit_user_registration_path)
    end

    itinerary = @search.itinerary
    itinerary.update!(user: current_user)
    itinerary.find_places_later(@search.kinds, **@search.options)
    itinerary.write_later(:info, current_user)
    redirect_to itinerary, status: :see_other
  end

  def update
    @itinerary = current_user.trips.find(params[:id])
    unless @itinerary.update(params.require(:itinerary).permit(:start_date, :end_date))
      flash[:error] = @itinerary.errors.full_messages.to_sentence
    end
    redirect_back_or_to(@itinerary, allow_other_host: false, status: :see_other)
  end

  def destroy
    current_user.itineraries.find(params[:id]).destroy!
    redirect_to itineraries_path, status: :see_other
  end
end
