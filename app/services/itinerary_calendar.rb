# frozen_string_literal: true

# A trip as an iCalendar file (RFC 5545), for Google Calendar, Apple Calendar and friends.
class ItineraryCalendar
  def initialize(itinerary)
    @itinerary = itinerary
  end

  def to_ics
    lines = ['BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Skedaddle//Trip//EN',
             "X-WR-CALNAME:#{escape(@itinerary.city)}", *trip,
             *@itinerary.stops.includes(:place).flat_map { |stop| event(stop) }, 'END:VCALENDAR']
    lines.map { |line| "#{fold(line)}\r\n" }.join
  end

  private

  def trip
    vevent("trip-#{@itinerary.id}", "Trip to #{@itinerary.city}",
           'TRANSP:TRANSPARENT', *all_day(@itinerary.start_date, @itinerary.end_date))
  end

  def event(stop)
    vevent("stop-#{stop.id}", stop.name, *times(stop),
           ("LOCATION:#{escape(stop.place.address)}" if stop.place&.address),
           ("DESCRIPTION:#{escape(stop.note)}" if stop.note.present?))
  end

  # Times are "floating": 9:00 means 9:00 wherever the traveller is.
  def times(stop)
    date = @itinerary.date_of(stop.day)
    return all_day(date, date) unless stop.starts_at

    starts = Time.utc(date.year, date.month, date.day, stop.starts_at.hour, stop.starts_at.min)
    ["DTSTART:#{starts.strftime('%Y%m%dT%H%M%S')}", 'DURATION:PT1H']
  end

  def all_day(first, last)
    ["DTSTART;VALUE=DATE:#{first.strftime('%Y%m%d')}", "DTEND;VALUE=DATE:#{(last + 1).strftime('%Y%m%d')}"]
  end

  def vevent(uid, summary, *details)
    ['BEGIN:VEVENT', "UID:#{uid}@skedaddle", "DTSTAMP:#{@itinerary.updated_at.utc.strftime('%Y%m%dT%H%M%SZ')}",
     "SUMMARY:#{escape(summary)}", *details.compact, 'END:VEVENT']
  end

  def escape(text) = text.to_s.gsub(/[\\;,]/) { |char| "\\#{char}" }.gsub(/\r?\n/, '\n')

  # Lines are limited to 75 bytes; continuations start with a space.
  def fold(line)
    line.each_char.with_object([+'']) do |char, parts|
      parts << +' ' if parts.last.bytesize + char.bytesize > 75
      parts.last << char
    end.join("\r\n")
  end
end
