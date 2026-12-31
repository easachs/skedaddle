# frozen_string_literal: true

# Things to do and places to eat, from Yelp
class BusinessService < ApiClient
  class << self
    def near(location, interest:, sort: 'best_match', budget: nil, distance: 15)
      params = { latitude: location.lat, longitude: location.lon, categories: interest.categories, limit: 5,
                 radius: distance * 1_000, sort_by: sort }
      params[:price] = budget if budget && interest.group == 'restaurants'

      response = cached_json(params) { connection.get('search', params) }
      Array(response&.dig(:businesses)).map { |business| build(business, interest) }
    end

    private

    def build(business, interest)
      Place.new(group: interest.group, kind: interest.name,
                name: business[:name], rating: business[:rating], price: business[:price],
                categories: business[:categories]&.pluck(:title)&.join(', '),
                address: business.dig(:location, :display_address)&.join(', '),
                phone: business[:display_phone], url: business[:url], thumbnail: business[:image_url],
                lat: business.dig(:coordinates, :latitude), lon: business.dig(:coordinates, :longitude))
    end

    def connection
      connect('https://api.yelp.com/v3/businesses',
              headers: { 'Authorization' => "Bearer #{ENV.fetch('YELP_API_KEY', nil)}" })
    end
  end
end
