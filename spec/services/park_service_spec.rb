# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

RSpec.describe ParkService do
  it 'sends the RapidAPI host header' do
    host = 'trailapi-trailapi.p.rapidapi.com'
    request = stub_request(:get, "https://#{host}/activity/")
              .with(query: { lat: '39.74', lon: '-104.99', limit: '5', radius: '100' },
                    headers: { 'X-RapidAPI-Host' => host })
              .to_return(status: 200, body: '{}')

    described_class.near({ lat: 39.74, lon: -104.99 })

    expect(request).to have_been_requested.once
  end

  describe 'gets parks', vcr: 'denver_search' do
    let(:response) { described_class.near({ lat: 39.7392358, lon: -104.990251 }) }

    it 'as hash with parks array' do
      expect(response).to be_a(Hash)
    end

    describe 'with keys' do
      it 'name' do
        expect(response.values).to all(have_key(:name))
      end

      it 'city' do
        expect(response.values).to all(have_key(:city))
      end

      it 'state' do
        expect(response.values).to all(have_key(:state))
      end

      it 'country' do
        expect(response.values).to all(have_key(:country))
      end

      it 'description' do
        expect(response.values).to all(have_key(:description))
      end

      it 'directions' do
        expect(response.values).to all(have_key(:directions))
      end

      it 'activities' do
        expect(response.values).to all(have_key(:activities))
      end
    end
  end

  describe 'sad path' do
    it 'errors gracefully with bad search' do
      response = described_class.near('Nonexistent')
      expect(response).to be_nil
    end

    it 'errors gracefully with blank search' do
      response = described_class.near('')
      expect(response).to be_nil
    end

    it 'errors gracefully with nil search' do
      response = described_class.near(nil)
      expect(response).to be_nil
    end

    it 'errors gracefully with empty search' do
      response = described_class.near({})
      expect(response).to be_nil
    end
  end
end
