# frozen_string_literal: true

class TripCardComponent < ViewComponent::Base
  with_collection_parameter :trip
  attr_reader :trip

  def initialize(trip:)
    super()
    @trip = trip
  end

  def photo = trip.places.map(&:thumbnail).find(&:present?)
end
