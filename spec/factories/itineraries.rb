# frozen_string_literal: true

# == Schema Information
#
# Table name: itineraries
#
#  id               :bigint           not null, primary key
#  city             :string
#  country          :string
#  end_date         :date
#  lat              :float
#  lon              :float
#  open_to_editors  :boolean          default(FALSE), not null
#  pending_searches :integer          default(0), not null
#  region           :string
#  search           :string
#  share_token      :string
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :bigint           not null
#
# Indexes
#
#  index_itineraries_on_share_token  (share_token) UNIQUE
#  index_itineraries_on_user_id      (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :itinerary do
    search { 'Denver, CO, USA' }
    city { 'Denver' }
    region { 'Colorado' }
    country { 'United States' }
    lat { 39.7392358 }
    lon { -104.990251 }
    start_date { Date.current + 10 }
    end_date { Date.current + 12 }
    user
  end
end
