# frozen_string_literal: true

# Airports and hospitals, from Google Places
class PlaceService < ApiClient
  # Group => [Google place type, search radius in meters]
  TYPES = { 'airports' => ['airport', 50_000], 'hospitals' => ['hospital', 5_000] }.freeze
  FIELDS = 'places.formattedAddress,places.displayName,places.location'

  class << self
    def near(location, group)
      type, radius = TYPES.fetch(group)

      response = cached_json(group, location.lat, location.lon) do
        connection.post('/v1/places:searchNearby', payload(location, type, radius))
      end
      Array(response&.dig(:places)).first(2).map { |place| build(place, group) }
    end

    private

    def payload(location, type, radius)
      center = { latitude: location.lat, longitude: location.lon }
      { includedTypes: [type], maxResultCount: 5, locationRestriction: { circle: { center:, radius: } } }
    end

    def build(place, group)
      Place.new(group:, name: place.dig(:displayName, :text), address: place[:formattedAddress],
                lat: place.dig(:location, :latitude), lon: place.dig(:location, :longitude))
    end

    def connection
      connect('https://places.googleapis.com', headers: { 'X-Goog-Api-Key' => ENV.fetch('GOOGLE_MAPS_KEY', nil).to_s,
                                                          'X-Goog-FieldMask' => FIELDS })
    end
  end
end
