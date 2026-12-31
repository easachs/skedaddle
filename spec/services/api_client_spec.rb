# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApiClient do
  let(:url) { %r{maps.googleapis.com/maps/api/geocode} }
  let(:cache) { ActiveSupport::Cache::MemoryStore.new }

  before { allow(Rails).to receive(:cache).and_return(cache) }

  def geocode = GeocodeService.geocode('Denver')

  { 'an error status' => { status: 500, body: '{}' }, 'a page instead of JSON' => { status: 200, body: '<html>' },
    'a list instead of an object' => { status: 200, body: '[]' } }.each do |problem, response|
    it "treats #{problem} as no answer" do
      stub_request(:get, url).to_return(response)
      expect(geocode).to be_nil
    end
  end

  it 'treats a timeout as no answer' do
    stub_request(:get, url).to_timeout
    expect(geocode).to be_nil
  end

  it 'does not log URLs, which can hold API keys' do
    stub_request(:get, url).to_return(status: 403)
    allow(Rails.logger).to receive(:warn)
    geocode

    expect(Rails.logger).to have_received(:warn).with('GeocodeService failed (Faraday::ForbiddenError 403)')
  end

  it 'remembers answers but not failures' do
    request = stub_request(:get, url).to_return({ status: 500 }, { status: 200, body: '{"results":[]}' })
    3.times { geocode }

    expect(request).to have_been_requested.twice
  end
end
