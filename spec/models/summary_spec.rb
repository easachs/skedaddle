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
require 'rails_helper'

RSpec.describe Summary do
  let(:itinerary) { create(:itinerary) }
  let(:author) { itinerary.user }
  let(:summary) { itinerary.summaries.create!(kind: :info, status: :pending) }

  it { is_expected.to belong_to(:itinerary) }

  it 'needs a response once it is ready' do
    expect(described_class.new(status: :ready)).to validate_presence_of(:response)
    expect(described_class.new(status: :pending)).not_to validate_presence_of(:response)
  end

  it 'spends a credit when it succeeds' do
    allow(GptService).to receive(:info).with('Denver, CO, USA').and_return('<p>Hi</p>')

    expect { summary.write!(author) }.to change { author.reload.credit }.by(-1)
    expect(summary.reload).to have_attributes(status: 'ready', response: '<p>Hi</p>')
  end

  it 'costs nothing, and keeps what was there, when it fails' do
    summary.update!(response: '<p>Before</p>')
    allow(GptService).to receive(:info).and_return(nil)

    expect { summary.write!(author) }.not_to(change { author.reload.credit })
    expect(summary.reload).to have_attributes(status: 'failed', response: '<p>Before</p>')
  end

  it 'does not take credit below zero' do
    allow(GptService).to receive(:info).and_return('<p>Hi</p>')
    author.update!(credit: 0)
    summary.write!(author)

    expect(summary.reload).to be_failed
    expect(author.reload.credit).to eq(0)
  end
end
