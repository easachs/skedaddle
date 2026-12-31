# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TripPlanner do
  let(:itinerary) { create(:itinerary) }
  let(:planner) { described_class.new(itinerary) }
  let!(:museum) { create(:place, itinerary:, name: 'Art Museum', favorited: true) }

  def suggestion(**) = { place_id: nil, title: 'Union Station', time: '09:30', note: 'Go early.', ** }
  def draft(*days) = { overview: '<p>Fun</p>', days: days.map { |stops| { stops: } } }

  it 'tells the AI what it needs to know' do
    create(:place, :airport, itinerary:, name: 'DEN')
    create(:stop, itinerary:, title: 'Lunch with Sam', day: 2, starts_at: '12:00')
    create(:stop, itinerary:, place: create(:place, itinerary:, name: 'City Zoo'), day: 1)
    allow(GptService).to receive(:plan)
    planner.draft

    expect(GptService).to have_received(:plan) do |prompt|
      expect(prompt).to include('Plan 3 days in Denver, CO, USA', "#{museum.id}: Art Museum (Museums, a favorite)",
                                'Day 2, 12:00, Lunch with Sam', 'Day 1, City Zoo')
      expect(prompt).not_to include('DEN')
      expect(prompt).not_to include(': City Zoo')
    end
  end

  it 'turns a draft into stops, linked to saved places' do
    planner.apply(draft([suggestion(place_id: museum.id, title: 'The Art Museum'), suggestion],
                        [suggestion(title: 'City Park')]))

    expect(itinerary.stops.map { |stop| [stop.day, stop.name, stop.place] })
      .to eq([[1, 'Art Museum', museum], [1, 'Union Station', nil], [2, 'City Park', nil]])
    expect(itinerary.stops.first).to have_attributes(note: 'Go early.', generated: true)
    expect(itinerary.stops.first.starts_at.strftime('%H:%M')).to eq('09:30')
  end

  it 'replaces untouched suggestions and keeps everything else' do
    planner.apply(draft([suggestion(title: 'Edited'), suggestion(title: 'Untouched')]))
    itinerary.stops.find_by(title: 'Edited').update!(note: 'Mine now')
    planner.apply(draft([suggestion(title: 'New')]))

    expect(itinerary.stops.reload.map(&:name)).to contain_exactly('Edited', 'New')
  end

  it 'fits suggestions around what is there, in time order' do
    create(:stop, itinerary:, title: 'Coffee', starts_at: '08:00')
    create(:stop, itinerary:, title: 'Dinner', starts_at: '18:30')
    create(:stop, itinerary:, title: 'Whenever')
    planner.apply(draft([suggestion(title: 'Walk', time: '09:00'), suggestion(title: 'Lunch', time: '12:30'),
                         suggestion(title: 'Stargazing', time: '21:00')]))

    expect(itinerary.stops.map(&:name)).to eq(%w[Coffee Walk Lunch Dinner Whenever Stargazing])
  end

  it 'does not repeat what is already planned, whatever the AI says' do
    kept = create(:stop, itinerary:, title: 'Pack and head home', day: 3)
    planner.apply(draft([suggestion(title: 'art museum '), suggestion(title: 'Pack and  Head Home')],
                        [suggestion(place_id: museum.id)]))

    expect(itinerary.stops.map { |stop| [stop.day, stop.name] }).to eq([[1, 'Art Museum'], [3, 'Pack and head home']])
    expect(itinerary.stops.first.place).to eq(museum)
    expect(kept.reload).not_to be_generated
  end

  it 'survives a sloppy answer' do
    stranger = create(:place)
    planner.apply(draft([suggestion(place_id: stranger.id), suggestion(place_id: museum.id),
                         suggestion(place_id: museum.id, time: 'noon')],
                        [], [], [suggestion(title: 'Day that does not exist')]))

    expect(itinerary.stops.map(&:name)).to eq(['Union Station', 'Art Museum'])
  end
end
