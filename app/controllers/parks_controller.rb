# frozen_string_literal: true

class ParksController < ApplicationController
  before_action :authenticate_user!

  def destroy
    park = current_user.parks.find(params[:id])
    park.destroy!
    redirect_to itinerary_path(park.itinerary)
  end
end
