# frozen_string_literal: true

class SummariesController < ApplicationController
  include TripScoped

  def create
    kind = params[:kind].presence_in(Summary.kinds.keys)
    return redirect_with_message(message: 'not_found', path: @itinerary) unless kind

    return_to_trip(error: (t('flash.messages.no_credit') unless @itinerary.write_later(kind, current_user)))
  end
end
