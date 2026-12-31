# frozen_string_literal: true

# One kind of place near a destination. Each loads in its own Turbo Frame, so slow APIs never hold up fast ones.
class SuggestionsController < ApplicationController
  include Searchable
  include Throttled

  throttle to: 200, within: 10.minutes
  before_action :set_search

  def show
    @kind = params[:id]
    @places = @search.destination ? PlaceFinder.call(@kind, near: @search.destination, **@search.options) : []
  end
end
