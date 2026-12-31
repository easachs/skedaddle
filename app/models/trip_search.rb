# frozen_string_literal: true

# Where, when and what someone is looking for. It lives in the URL, so a search can be reloaded, shared or saved.
class TripSearch
  include ActiveModel::Model
  include ActiveModel::Attributes

  SORTS = { 'Best match' => 'best_match', 'Rating' => 'rating', 'Distance' => 'distance' }.freeze
  BUDGETS = { '$' => '1', '$$' => '1,2', '$$$' => '1,2,3', '$$$$' => '1,2,3,4' }.freeze
  RADIUS = (5..40)
  DEFAULT_INTERESTS = %w[Landmarks Museums Cafes].freeze

  attribute :search, :string
  attribute :start_date, :date, default: -> { Date.current }
  attribute :end_date, :date, default: -> { Date.current + 2 }
  attribute :interests, default: -> { [] }
  attribute :sort, :string, default: 'best_match'
  attribute :budget, :string
  attribute :distance, :integer, default: 15

  validate :destination_is_usable
  validate :dates_are_usable, if: -> { errors.empty? }

  def destination = @destination ||= GeocodeService.geocode(search)
  def itinerary = @itinerary ||= Itinerary.new(**destination.trip_attributes, start_date:, end_date:)

  def interests = Interest.names & Array(super)
  def kinds = PlaceFinder::ESSENTIALS + interests

  def options
    { sort: SORTS.value?(sort) ? sort : 'best_match',
      budget: budget.presence_in(BUDGETS.values),
      distance: (distance || 15).clamp(RADIUS.begin, RADIUS.end) }
  end

  def to_params = attributes.merge('interests' => interests).compact_blank

  private

  def destination_is_usable
    return errors.add(:search, :not_found) unless destination

    errors.add(:search, :too_broad, place: destination.city) if destination.too_broad?
  end

  def dates_are_usable
    itinerary.validate
    %i[start_date end_date].each { |date| itinerary.errors[date].each { |message| errors.add(date, message) } }
  end
end
