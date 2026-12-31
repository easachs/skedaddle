# frozen_string_literal: true

# == Schema Information
#
# Table name: memberships
#
#  id           :bigint           not null, primary key
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#  user_id      :bigint           not null
#
# Indexes
#
#  index_memberships_on_itinerary_id_and_user_id  (itinerary_id,user_id) UNIQUE
#  index_memberships_on_user_id                   (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#  fk_rails_...  (user_id => users.id)
#
# Lets someone other than its owner edit a trip.
class Membership < ApplicationRecord
  belongs_to :itinerary, touch: true
  belongs_to :user

  validates :user_id, uniqueness: { scope: :itinerary_id }
end
