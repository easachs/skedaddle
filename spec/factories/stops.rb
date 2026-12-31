# frozen_string_literal: true

FactoryBot.define do
  factory :stop do
    itinerary
    day { 1 }
    title { 'Wander around' }
  end
end
