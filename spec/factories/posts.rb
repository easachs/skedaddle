# frozen_string_literal: true

FactoryBot.define do
  factory :post do
    city { 'Denver' }
    country { 'United States' }
    title { "Discover #{city}" }
    content { '<p>A mile up.</p>' }
    published { true }
  end
end
