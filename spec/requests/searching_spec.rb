# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Searching', type: :request do
  before { stub_geocode }

  it 'loads each kind of place in its own frame' do
    get new_itinerary_path(search: 'Denver', interests: %w[Museums Cafes])

    %w[museums cafes trails airports hospitals].each do |kind|
      assert_select "turbo-frame#suggestions_#{kind}[loading=lazy][src*='search=Denver']"
    end
  end

  it 'shows suggestions, and says so when there are none' do
    allow(PlaceFinder).to receive(:call).with('Cafes', hash_including(distance: 25))
                                        .and_return([build(:place, name: 'Little Owl', itinerary: nil)], [])

    get suggestion_path('Cafes', search: 'Denver', distance: 25)
    expect(response.body).to include('Little Owl')
    get suggestion_path('Cafes', search: 'Denver', distance: 25)
    expect(response.body).to include('Nothing turned up nearby.')
  end

  it 'shows the weather' do
    allow(WeatherService).to receive(:forecast)
      .and_return([Forecast.new(date: Date.new(2027, 5, 1), high: 71, low: 48, description: 'Clouds')])
    get forecast_path(search: 'Denver')

    expect(response.body).to include('Sat', '71°', 'Clouds')
  end

  it 'has a limit, because searches can cost money' do
    allow(Rails).to receive(:cache).and_return(ActiveSupport::Cache::MemoryStore.new)
    allow(WeatherService).to receive(:forecast).and_return([])
    100.times { get forecast_path(search: 'Denver') }
    expect(response).to have_http_status(:ok)

    get forecast_path(search: 'Denver')
    expect(response).to have_http_status(:too_many_requests)
  end

  it 'has pages to browse' do
    create_list(:post, 9)
    [root_path, posts_path, posts_path(page: 2), post_path(Post.last), new_user_session_path, new_user_password_path,
     received_path].each do |path|
      get path
      expect(response).to have_http_status(:ok), path
    end
  end
end
