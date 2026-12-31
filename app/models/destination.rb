# frozen_string_literal: true

# Somewhere a trip can go, as described by the Google geocoder.
Destination = Data.define(:search, :city, :region, :country, :lat, :lon, :span) do
  # Not everywhere has a "locality": Tokyo is a region, Singapore a country and Zion a park. When there is none, the
  # first component is the most specific name available.
  def self.from_google(result)
    names = result[:address_components].flat_map { |part| part[:types].map { |type| [type, part[:long_name]] } }.to_h

    new(search: result[:formatted_address],
        city: names['locality'] || names['postal_town'] || result.dig(:address_components, 0, :long_name),
        region: names['administrative_area_level_1'], country: names['country'],
        lat: result.dig(:geometry, :location, :lat), lon: result.dig(:geometry, :location, :lng),
        span: Destination.kilometers_across(result.dig(:geometry, :viewport)))
  end

  def self.kilometers_across(viewport)
    return 0 unless viewport

    south, west, north, east = viewport.values_at(:southwest, :northeast)
                                       .flat_map { |corner| corner.values_at(:lat, :lng) }
    height = (north - south) * 111
    width = ((east - west) % 360) * 111 * Math.cos((north + south) / 2 * Math::PI / 180)
    Math.hypot(height, width)
  end

  # Tokyo and Bali make sense as one trip. Colorado and France do not.
  def too_broad? = span > 400

  def trip_attributes = to_h.except(:span)
end
