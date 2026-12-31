# frozen_string_literal: true

# Parks and trails, from TrailAPI. It can take well over ten seconds to answer, so never make anyone wait on it.
class ParkService < ApiClient
  HOST = 'trailapi-trailapi.p.rapidapi.com'

  class << self
    def near(location)
      params = { lat: location.lat, lon: location.lon, limit: 5, radius: 100 }

      response = cached_json(params) { connection.get('/activity/', params) }
      Array(response&.values).grep(Hash).map { |park| build(park) }
    end

    private

    def build(park)
      activities = park[:activities].presence || {}
      listing = activities.values.first || {}

      Place.new(group: 'parks', name: park[:name], address: address(park),
                categories: activities.keys.join(', ').presence,
                description: plain(park[:description]), directions: plain(park[:directions]),
                url: listing[:url], thumbnail: listing[:thumbnail],
                lat: park[:lat].presence&.to_f, lon: park[:lon].presence&.to_f)
    end

    def address(park)
      park.values_at(:city, :state, :country).reject { |part| part.blank? || ['All', 'Not found'].include?(part) }
          .join(', ').presence
    end

    def plain(html) = ActionView::Base.full_sanitizer.sanitize(CGI.unescapeHTML(html.to_s)).squish.presence

    def connection
      connect("https://#{HOST}", timeout: 20, headers: { 'X-RapidAPI-Host' => HOST,
                                                         'X-RapidAPI-Key' => ENV.fetch('RAPID_API_KEY', nil).to_s })
    end
  end
end
