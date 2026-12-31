# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ItineraryCalendar do
  let(:itinerary) { create(:itinerary, start_date: '2027-05-01', end_date: '2027-05-03') }
  let(:ics) { described_class.new(itinerary).to_ics }

  it 'has the whole trip, timed stops and all-day stops' do
    create(:stop, itinerary:, title: 'Brunch', day: 2, starts_at: '10:30')
    create(:stop, itinerary:, title: 'Wander', day: 3)

    expect(ics).to start_with("BEGIN:VCALENDAR\r\n").and end_with("END:VCALENDAR\r\n")
    expect(ics).to include('SUMMARY:Trip to Denver', 'DTSTART;VALUE=DATE:20270501', 'DTEND;VALUE=DATE:20270504',
                           'SUMMARY:Brunch', 'DTSTART:20270502T103000', 'SUMMARY:Wander', 'DTSTART;VALUE=DATE:20270503')
  end

  it 'escapes text and folds long lines' do
    create(:stop, itinerary:, title: 'Eat; drink, nap', note: "Línea uno\n#{'é' * 80}")

    expect(ics).to include('SUMMARY:Eat\; drink\, nap', 'Línea uno\n')
    expect(ics.split("\r\n").map(&:bytesize).max).to be <= 75
  end
end
