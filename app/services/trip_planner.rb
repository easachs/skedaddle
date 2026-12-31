# frozen_string_literal: true

# Asks the AI to spread a trip's places over its days, and turns the answer into stops anyone can rearrange.
class TripPlanner
  MAX_DAYS = 10

  attr_reader :itinerary

  def initialize(itinerary)
    @itinerary = itinerary
  end

  def draft = GptService.plan(prompt)

  # Stops people added or edited stay put. Only untouched suggestions are replaced.
  def apply(draft)
    itinerary.stops.where(generated: true).destroy_all
    draft[:days].first(days).each.with_index(1) { |day, number| schedule(day[:stops], number) }
  end

  private

  def days = [itinerary.length, MAX_DAYS].min
  def places = @places ||= itinerary.places.destinations.index_by(&:id)
  def kept_stops = itinerary.stops.where(generated: false).includes(:place)
  def key(name) = name.to_s.squish.downcase

  # Slots each suggestion in before the next later stop, without reordering what is already there.
  def schedule(suggestions, day)
    order = itinerary.stops.where(day:).to_a
    suggestions.filter_map { |suggestion| build(suggestion, day) }.each do |stop|
      later = order.index { |other| stop.starts_at && other.starts_at && other.starts_at > stop.starts_at }
      order.insert(later || -1, stop)
    end
    order.each.with_index(1) { |stop, position| stop.update!(position:) }
  end

  def build(suggestion, day)
    place = saved_place(suggestion)
    title = suggestion[:title] unless place
    name = key(place&.name || title)
    return if name.blank? || !scheduled.add?(name)

    Stop.new(itinerary:, day:, place:, title:, note: suggestion[:note], generated: true,
             starts_at: suggestion[:time][/\A\d{1,2}:\d{2}\z/])
  end

  # The AI does not always follow instructions, so match places by name too, and drop anything repeated.
  def saved_place(suggestion)
    places[suggestion[:place_id]] || places.values.find { |place| key(place.name) == key(suggestion[:title]) }
  end

  def scheduled = @scheduled ||= kept_stops.to_set { |stop| key(stop.name) }

  def prompt
    unscheduled = places.values - kept_stops.map(&:place)
    [
      "Plan #{days} #{'day'.pluralize(days)} in #{itinerary.search}, starting #{itinerary.start_date.to_fs(:long)}.",
      list('Places the traveller saved (id: name)', unscheduled.map { |place| describe(place) }),
      list('Already scheduled. Plan around these, count them towards each day, and do not repeat them',
           kept_stops.map { |stop| describe_stop(stop) })
    ].compact.join("\n\n")
  end

  def describe(place) = "#{place.id}: #{place.name} (#{place.label}#{', a favorite' if place.favorited?})"

  def describe_stop(stop) = ["Day #{stop.day}", stop.starts_at&.strftime('%H:%M'), stop.name].compact.join(', ')

  def list(heading, lines) = lines.any? ? "#{heading}:\n#{lines.join("\n")}" : nil
end
