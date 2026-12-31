# frozen_string_literal: true

# Finds places of one kind near a location, whichever API knows about them.
class PlaceFinder
  ESSENTIALS = %w[trails airports hospitals].freeze

  def self.call(kind, near:, **)
    case kind
    when 'trails' then ParkService.near(near)
    when 'airports', 'hospitals' then PlaceService.near(near, kind)
    else
      interest = Interest.find(kind)
      interest ? BusinessService.near(near, interest:, **) : []
    end
  end
end
