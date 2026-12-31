# frozen_string_literal: true

class ForecastsController < ApplicationController
  include Searchable
  include Throttled

  throttle to: 100, within: 10.minutes
  before_action :set_search

  def show
    @forecast = @search.destination ? WeatherService.forecast(@search.destination) : []
  end
end
