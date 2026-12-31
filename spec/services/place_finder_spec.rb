# frozen_string_literal: true

require 'rails_helper'

# Runs each client against a recorded search for Denver.
RSpec.describe PlaceFinder, vcr: 'denver_search' do
  def find(kind, **) = described_class.call(kind, near: denver, **)

  it 'geocodes a destination' do
    expect(GeocodeService.geocode('Denver')).to have_attributes(**denver.to_h.except(:span), too_broad?: false)
  end

  it 'finds businesses' do
    bakeries = find('Bakeries')

    expect(bakeries.map(&:name)).to include('The Denver Central Market', 'LoDough Bakery')
    expect(bakeries).to all(be_valid.or(have_attributes(errors: have_key(:itinerary))))
    expect(bakeries.first).to have_attributes(group: 'restaurants', kind: 'Bakeries', address: /Denver, CO/,
                                              rating: be_between(1, 5), mappable?: true,
                                              website: %r{\Ahttps://www.yelp.com})
  end

  it 'finds parks, with readable descriptions' do
    parks = find('trails')

    expect(parks.map(&:name)).to include('Bear Creek Regional Park')
    expect(parks).to all(have_attributes(group: 'parks', mappable?: true))
    expect(parks.filter_map(&:description).join).not_to match(/<br|&lt;/)
  end

  it 'finds airports and hospitals' do
    expect(find('airports').map(&:name)).to include('Denver International Airport')
    expect(find('hospitals')).to all(have_attributes(group: 'hospitals'))
  end

  it 'summarizes the weather by day' do
    forecast = WeatherService.forecast(denver)

    expect(forecast.size).to eq(5)
    expect(forecast.map(&:date)).to eq(forecast.map(&:date).uniq.sort)
    expect(forecast).to all(satisfy { |day| day.low <= day.high && day.description.present? })
  end

  it 'finds nothing for a kind it does not know' do
    expect(find('Volcanoes')).to eq([])
  end
end
