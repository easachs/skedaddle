# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Stop do
  let(:itinerary) { create(:itinerary) }

  it { is_expected.to belong_to(:itinerary) }
  it { is_expected.to belong_to(:place).optional }

  it 'takes its name from its place, or its own title' do
    expect(build(:stop, place: build(:place, name: 'Red Rocks'), title: nil).name).to eq('Red Rocks')
    expect(build(:stop, title: 'Nap').name).to eq('Nap')
    expect(build(:stop, title: ' ')).not_to be_valid
  end

  it 'has to fall within the trip' do
    expect(build(:stop, itinerary:, day: 3)).to be_valid
    expect(build(:stop, itinerary:, day: 4)).not_to be_valid
    expect(build(:stop, itinerary:, day: 0)).not_to be_valid
  end

  it 'joins the end of its day' do
    stops = Array.new(3) { create(:stop, itinerary:) }
    expect(itinerary.stops.reload).to eq(stops)
  end

  it 'belongs to the traveller once they edit it, but not when it merely shifts' do
    stop = create(:stop, itinerary:, generated: true)
    stop.update!(position: 5)
    expect(stop).to be_generated

    stop.update!(note: 'Book ahead')
    expect(stop).not_to be_generated
  end
end
