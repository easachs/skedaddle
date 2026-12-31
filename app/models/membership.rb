# frozen_string_literal: true

# Lets someone other than its owner edit a trip.
class Membership < ApplicationRecord
  belongs_to :itinerary, touch: true
  belongs_to :user

  validates :user_id, uniqueness: { scope: :itinerary_id }
end
