# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Destination do
  def result(components, southwest: [39.6, -105.1], northeast: [39.9, -104.6])
    corner = ->((lat, lng)) { { lat:, lng: } }
    { address_components: components.map { |type, name| { long_name: name, types: [type, 'political'] } },
      formatted_address: components.values.join(', '),
      geometry: { location: { lat: 39.7, lng: -104.9 },
                  viewport: { southwest: corner.call(southwest), northeast: corner.call(northeast) } } }
  end

  it 'reads a city' do
    destination = described_class.from_google(
      result({ 'locality' => 'Denver', 'administrative_area_level_1' => 'Colorado', 'country' => 'United States' })
    )

    expect(destination).to have_attributes(city: 'Denver', region: 'Colorado', country: 'United States', lat: 39.7,
                                           lon: -104.9, too_broad?: false)
    expect(destination.trip_attributes.keys).to eq(%i[search city region country lat lon])
  end

  it 'accepts places that are not cities' do
    { 'administrative_area_level_1' => 'Tokyo', 'country' => 'Singapore', 'establishment' => 'Zion National Park',
      'sublocality' => 'Brooklyn' }.each do |type, name|
      expect(described_class.from_google(result({ type => name }))).to have_attributes(city: name, too_broad?: false)
    end
  end

  it 'knows when a place is too big for one trip' do
    colorado = result({ 'administrative_area_level_1' => 'Colorado' }, southwest: [36.99, -109.06],
                                                                       northeast: [41, -102.04])
    expect(described_class.from_google(colorado)).to be_too_broad
  end

  it 'measures across the date line' do
    fiji = result({ 'country' => 'Taveuni' }, southwest: [-17, 179.8], northeast: [-16.7, -179.8])
    expect(described_class.from_google(fiji)).not_to be_too_broad
  end
end
