# frozen_string_literal: true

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
