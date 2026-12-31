# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TripSearch do
  before { stub_geocode }

  let(:search) { described_class.new(search: 'Denver', start_date: '2027-05-01', end_date: '2027-05-03') }

  it 'builds a trip' do
    expect(search).to be_valid
    expect(search.itinerary).to have_attributes(city: 'Denver', start_date: Date.new(2027, 5, 1), length: 3)
  end

  it 'explains what is wrong' do
    stub_geocode(nil)
    expect(search).not_to be_valid
    expect(search.errors[:search].sole).to include("couldn't find")
  end

  it 'turns away places too big to plan' do
    stub_geocode(denver.with(city: 'Colorado', span: 750))
    expect(search).not_to be_valid
    expect(search.errors[:search].sole).to include('Colorado is a lot of ground')
  end

  it 'rejects impossible dates' do
    search.end_date = '2027-04-01'
    expect(search).not_to be_valid
    search.end_date = 'soon'
    expect(described_class.new(search: 'Denver', end_date: 'soon')).not_to be_valid
  end

  it 'only passes known values on to paid APIs' do
    odd = described_class.new(interests: ['Museums', 'Lasers', ''], sort: 'hacked', budget: '9', distance: 9_000)

    expect(odd.interests).to eq(['Museums'])
    expect(odd.kinds).to eq(%w[trails airports hospitals Museums])
    expect(odd.options).to eq(sort: 'best_match', budget: nil, distance: 40)
  end

  it 'survives a round trip through the URL' do
    original = described_class.new(search: 'Denver', interests: ['Museums'], budget: '1,2', distance: 25)
    expect(described_class.new(original.to_params).attributes).to eq(original.attributes)
  end
end
