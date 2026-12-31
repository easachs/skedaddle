# frozen_string_literal: true

# == Schema Information
#
# Table name: stops
#
#  id           :bigint           not null, primary key
#  day          :integer          not null
#  generated    :boolean          default(FALSE), not null
#  note         :text
#  position     :integer          default(0), not null
#  starts_at    :time
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#  place_id     :bigint
#
# Indexes
#
#  index_stops_on_itinerary_id                       (itinerary_id)
#  index_stops_on_itinerary_id_and_day_and_position  (itinerary_id,day,position)
#  index_stops_on_place_id                           (place_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#  fk_rails_...  (place_id => places.id)
#
FactoryBot.define do
  factory :stop do
    itinerary
    day { 1 }
    title { 'Wander around' }
  end
end
