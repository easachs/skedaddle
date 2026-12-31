# frozen_string_literal: true

# == Schema Information
#
# Table name: summaries
#
#  id           :bigint           not null, primary key
#  kind         :integer          default("plan"), not null
#  response     :text
#  status       :integer          default("ready"), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  itinerary_id :bigint           not null
#
# Indexes
#
#  index_summaries_on_itinerary_id_and_kind  (itinerary_id,kind) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (itinerary_id => itineraries.id)
#
class Summary < ApplicationRecord
  STALLED_AFTER = 2.minutes

  belongs_to :itinerary, touch: true

  enum :kind, { plan: 0, info: 1 }
  enum :status, { ready: 0, pending: 1, failed: 2 }

  validates :kind, presence: true, uniqueness: { scope: :itinerary_id }
  validates :response, presence: true, if: :ready?

  # A pending summary whose job was lost to a restart can be asked for again.
  def writing? = pending? && updated_at > STALLED_AFTER.ago

  # Credit is only spent once there is something to show for it.
  def write!(author)
    planner = TripPlanner.new(itinerary) if plan?
    draft = planner ? planner.draft : GptService.info(itinerary.search)
    return failed! if draft.blank?

    author.with_lock do
      next failed! unless author.credit_left?

      planner&.apply(draft)
      update!(status: :ready, response: planner ? draft[:overview] : draft)
      author.spend_credit!
    end
  end
end
