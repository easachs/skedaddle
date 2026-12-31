# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ParkService do
  let(:park) do
    { name: 'Green Mountain', city: 'Denver', state: 'Colorado', country: 'All', lat: '39.69', lon: '-105.19',
      description: 'Three areas.&lt;br /&gt;One &lt;b&gt;loop&lt;/b&gt;.', directions: '',
      activities: { hiking: { url: 'http://trails.test/1', thumbnail: 'http://trails.test/1.jpg' }, biking: {} } }
  end

  def respond_with(body)
    stub_request(:get, "https://#{described_class::HOST}/activity/")
      .with(query: hash_including(limit: '5'), headers: { 'X-RapidAPI-Host' => described_class::HOST })
      .to_return(body: body.to_json)
  end

  it 'builds places' do
    respond_with('1' => park)

    expect(described_class.near(denver).sole).to have_attributes(
      group: 'parks', name: 'Green Mountain', address: 'Denver, Colorado', categories: 'hiking, biking',
      description: 'Three areas.One loop.', directions: nil, url: 'http://trails.test/1', lat: 39.69, lon: -105.19
    )
  end

  it 'finds nothing when it is told off instead of answered' do
    respond_with(message: 'You have exceeded the rate limit')
    expect(described_class.near(denver)).to eq([])
  end
end
