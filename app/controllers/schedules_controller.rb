# frozen_string_literal: true

# Saves the order of a day after dragging
class SchedulesController < ApplicationController
  include TripScoped

  def update
    @itinerary.arrange_day(params.require(:day).to_i, params.require(:stop_ids))
    head :no_content
  end
end
