# frozen_string_literal: true

class GeocodeService < ApiClient
  class << self
    def geocode(query)
      query = query.to_s.squish
      return if query.blank?

      response = cached_json(query.downcase, expires_in: 30.days) do
        connection.get('/maps/api/geocode/json', address: query)
      end
      result = response&.dig(:results, 0)
      Destination.from_google(result) if result
    end

    private

    def connection
      connect('https://maps.googleapis.com', params: { key: ENV.fetch('GOOGLE_MAPS_KEY', nil) })
    end
  end
end
