# frozen_string_literal: true

# == Schema Information
#
# Table name: packing_items
#
#  id           :bigint           not null, primary key
#  content      :string           not null
#  packed       :boolean          default(FALSE), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#
# Indexes
#
#  index_packing_items_on_itinerary_id  (itinerary_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#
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
