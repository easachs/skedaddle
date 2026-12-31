# frozen_string_literal: true

module ApplicationHelper
  DAY_COLORS = %w[#006d77 #ad5538 #5b4b8a #2f7d32 #b8860b #a23b72 #2b59c3].freeze
  UNPLANNED_COLOR = '#64748b'

  ICONS = {
    plus: 'M12 4.5v15m7.5-7.5h-15',
    close: 'M6 18 18 6M6 6l12 12',
    link: 'M13.19 8.688a4.5 4.5 0 0 1 1.242 7.244l-4.5 4.5a4.5 4.5 0 0 1-6.364-6.364l1.757-1.757m13.35-.622 ' \
          '1.757-1.757a4.5 4.5 0 0 0-6.364-6.364l-4.5 4.5a4.5 4.5 0 0 0 1.242 7.244',
    pencil: 'm16.862 4.487 1.687-1.688a1.875 1.875 0 1 1 2.652 2.652L10.582 16.07a4.5 4.5 0 0 1-1.897 1.13L6 18l.8-' \
            '2.685a4.5 4.5 0 0 1 1.13-1.897l8.932-8.931Zm0 0L19.5 7.125',
    calendar: 'M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 0 1 2.25-2.25h13.5A2.25 2.25 0 0 1 21 7.5v11.25m-18 ' \
              '0A2.25 2.25 0 0 0 5.25 21h13.5A2.25 2.25 0 0 0 21 18.75m-18 0v-7.5A2.25 2.25 0 0 1 5.25 9h13.5A2.25 ' \
              '2.25 0 0 1 21 11.25v7.5',
    star: 'M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321' \
          '.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385' \
          'a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 ' \
          '20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321' \
          '-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z',
    grip: 'M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01'
  }.freeze

  def icon(name, class: 'h-5 w-5', filled: false)
    tag.svg(tag.path(d: ICONS.fetch(name)), class:, viewBox: '0 0 24 24', fill: filled ? 'currentColor' : 'none',
                                            stroke: 'currentColor', 'stroke-width': name == :grip ? 3 : 1.75,
                                            'stroke-linecap': 'round', 'stroke-linejoin': 'round', 'aria-hidden': true)
  end

  TRIP_TABS = %w[plan places guide packing].freeze

  # Tabs live in the URL, so they survive refreshes, the back button and being shared.
  def current_tab = params[:tab].presence_in(TRIP_TABS) || TRIP_TABS.first

  def day_color(day) = day ? DAY_COLORS[(day - 1) % DAY_COLORS.size] : UNPLANNED_COLOR

  def map_pins(itinerary) = itinerary.pins.map { |pin| pin.merge(color: day_color(pin['day'])) }

  def trip_dates(itinerary)
    first = itinerary.start_date
    last = itinerary.end_date
    return first.strftime('%b %-d, %Y') if first == last

    "#{first.strftime(first.year == last.year ? '%b %-d' : '%b %-d, %Y')} – #{last.strftime('%b %-d, %Y')}"
  end

  def countdown(itinerary)
    days = itinerary.days_to_go
    return "In #{pluralize(days, 'day')}" if days.positive?

    itinerary.end_date >= Date.current ? 'Happening now' : 'Been there'
  end

  # Free, and needs no key: https://developers.google.com/maps/documentation/urls
  def maps_search_url(*parts)
    query = { api: 1, query: parts.compact_blank.join(', ') }.to_query
    "https://www.google.com/maps/search/?#{query}"
  end
end
