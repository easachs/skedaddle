# frozen_string_literal: true

module Searchable
  extend ActiveSupport::Concern

  private

  def set_search
    @search = TripSearch.new(params.permit(:search, :start_date, :end_date, :sort, :budget, :distance, interests: []))
  end
end
