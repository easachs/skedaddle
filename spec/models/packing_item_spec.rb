# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PackingItem do
  let(:itinerary) { create(:itinerary) }

  it { is_expected.to belong_to(:itinerary) }
  it { is_expected.to validate_presence_of(:content) }

  it 'suggests basics plus extras that suit the trip, leaving out what is already listed' do
    create(:place, itinerary:, kind: 'Skiing')
    itinerary.packing_items.create!(content: 'Phone charger')
    suggestions = described_class.suggestions_for(itinerary)

    expect(suggestions).to include('Clothes for 3 days', 'ID or passport', 'Ski goggles')
    expect(suggestions).not_to include('Phone charger', 'Swimsuit')
  end
end
