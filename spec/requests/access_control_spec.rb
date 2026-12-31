# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Access control', type: :request do
  include Devise::Test::IntegrationHelpers

  let(:itinerary) { create(:itinerary) }
  let(:business) { create(:business, itinerary:, group: 'activities', kind: 'Museums') }
  let(:park) { create(:park, itinerary:) }

  shared_examples 'a protected trip' do
    it 'does not favorite or remove its businesses' do
      patch favorite_business_path(business)
      delete business_path(business)

      expect(business.reload.favorited).to be(false)
    end

    it 'does not remove its parks' do
      delete park_path(park)

      expect(Park.exists?(park.id)).to be(true)
    end

    it 'does not delete the trip' do
      delete itinerary_path(itinerary)

      expect(Itinerary.exists?(itinerary.id)).to be(true)
    end
  end

  context 'when signed out' do
    it_behaves_like 'a protected trip'
  end

  context "when signed in as someone else" do
    before { sign_in create(:user) }

    it_behaves_like 'a protected trip'
  end

  it 'lets the owner manage the trip' do
    sign_in itinerary.user

    patch favorite_business_path(business)
    expect(business.reload.favorited).to be(true)

    delete itinerary_path(itinerary)
    expect(Itinerary.exists?(itinerary.id)).to be(false)
  end

  describe 'destination posts' do
    let(:draft) { Post.create!(city: 'Oslo', title: 'Unfinished', content: 'Draft', published: false) }

    it 'hides drafts from visitors' do
      get post_path(draft)

      expect(response.body).not_to include('Unfinished')
    end
  end
end
