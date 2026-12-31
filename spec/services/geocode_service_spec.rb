# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GeocodeService do
  it 'finds nothing for a blank search, without asking' do
    expect(described_class.geocode(' ')).to be_nil
    expect(described_class.geocode(nil)).to be_nil
  end

  it 'finds nothing for a place that does not exist', vcr: 'bad_geocode' do
    expect(described_class.geocode('Nonexistent')).to be_nil
  end

  it 'sends other alphabets and symbols as they are' do
    request = stub_request(:get, /maps.googleapis.com/).with(query: hash_including(address: '東京 & more'))
                                                       .to_return(body: '{"results":[]}')
    described_class.geocode('東京 & more')
    expect(request).to have_been_requested
  end
end
