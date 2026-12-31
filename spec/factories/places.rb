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
FactoryBot.define do
  factory :place do
    itinerary
    group { 'activities' }
    kind { 'Museums' }
    sequence(:name) { |n| "Museum #{n}" }
    address { Faker::Address.full_address }
    lat { 39.7371 }
    lon { -104.9893 }

    trait(:park) { group { 'parks' } && kind { nil } }
    trait(:airport) { group { 'airports' } && kind { nil } }
  end
end
