# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BusinessService do
  let(:yelp) { stub_request(:get, /api.yelp.com/).to_return(body: '{"businesses":[]}') }

  it 'applies the budget to food but not to activities' do
    yelp
    described_class.near(denver, interest: Interest.find('Cafes'), budget: '1,2')
    described_class.near(denver, interest: Interest.find('Museums'), budget: '1,2')

    expect(a_request(:get, /api.yelp.com/).with(query: hash_including(price: '1,2'))).to have_been_made.once
    expect(yelp).to have_been_requested.twice
  end
end
