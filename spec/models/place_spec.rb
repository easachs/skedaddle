# frozen_string_literal: true

# == Schema Information
#
# Table name: places
#
#  id           :bigint           not null, primary key
#  address      :string
#  categories   :string
#  description  :text
#  directions   :text
#  favorited    :boolean          default(FALSE), not null
#  group        :string
#  kind         :string
#  lat          :float
#  lon          :float
#  name         :string
#  phone        :string
#  price        :string
#  rating       :decimal(2, 1)
#  thumbnail    :string
#  url          :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#
# Indexes
#
#  index_places_on_itinerary_id  (itinerary_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#
require 'rails_helper'

RSpec.describe Place do
  it { is_expected.to belong_to(:itinerary) }
  it { is_expected.to have_many(:stops).dependent(:destroy) }
  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to validate_inclusion_of(:group).in_array(described_class::GROUPS) }

  it 'only links to web addresses' do
    expect(described_class.new(url: 'https://yelp.com/x').website).to eq('https://yelp.com/x')
    expect(described_class.new(url: 'javascript:alert(1)').website).to be_nil
    expect(described_class.new.website).to be_nil
  end
end
