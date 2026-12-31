# frozen_string_literal: true

# == Schema Information
#
# Table name: posts
#
#  id         :bigint           not null, primary key
#  city       :string
#  content    :text
#  country    :string
#  published  :boolean          default(FALSE), not null
#  title      :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :post do
    city { 'Denver' }
    country { 'United States' }
    title { "Discover #{city}" }
    content { '<p>A mile up.</p>' }
    published { true }
  end
end
