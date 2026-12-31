# frozen_string_literal: true

class HomeController < ApplicationController
  def show
    flash.now[:notice] = t('flash.messages.paid') if params[:success] == 'true'
    @search = TripSearch.new(search: params[:search], interests: TripSearch::DEFAULT_INTERESTS)
    @posts = Post.published.recent.page(1).per(8)
    @itineraries = current_user.trips.upcoming_first.page(1).per(8) if current_user
  end
end
