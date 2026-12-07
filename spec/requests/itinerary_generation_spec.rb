# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Itinerary generation', type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  before { sign_in user }

  describe 'saving a trip' do
    before do
      allow(GeocodeFacade).to receive(:geocode).with('Denver').and_return(
        { search: 'Denver, CO, USA', city: 'Denver', lat: 39.74, lon: -104.99 }
      )
      airport = PlacePoro.new(displayName: { text: 'Denver International Airport' },
                              formattedAddress: '8500 Peña Blvd', group: 'airport')
      allow(ItineraryService).to receive(:prepare_items).and_return({ airports: [airport] })
      post prepare_itineraries_path, params: { search: 'Denver', start: '2026-12-12', end: '2026-12-13' }
    end

    it 'keeps the trip and its places when the summary fails, with no debit' do
      allow(GptService).to receive(:info).with('Denver').and_return(nil)

      expect { post itineraries_path }.to change { user.itineraries.count }.by(1)
                                      .and not_change_credit
      itinerary = user.itineraries.last
      expect(itinerary.airports.pluck(:name)).to eq(['Denver International Airport'])
      expect(itinerary.info).to be_nil
      expect(response).to redirect_to(itinerary_path(itinerary))
      expect(flash[:warning]).to include('Itinerary saved', 'No credit was used')
    end

    it 'saves the generated summary and debits one credit on success' do
      allow(GptService).to receive(:info).with('Denver').and_return('<p>Destination summary</p>')

      expect { post itineraries_path }.to change { user.reload.credit }.by(-1)

      itinerary = user.itineraries.last
      expect(itinerary.info.response).to eq('<p>Destination summary</p>')
      expect(response).to redirect_to(itinerary_path(itinerary))
      expect(flash[:warning]).to be_nil
    end
  end

  describe 'generating a plan' do
    let(:itinerary) { create(:itinerary, user:) }

    it 'does not debit a credit or save a plan on a failed first attempt' do
      allow(GptService).to receive(:plan).and_return(nil)

      expect { patch itinerary_path(itinerary) }.to not_change_credit

      expect(itinerary.plan).to be_nil
      expect(response).to redirect_to(itinerary_path(itinerary, tab: 'plan'))
      expect(flash[:warning]).to include('No credit was used')
    end

    it 'keeps an existing plan and credit balance when regeneration fails' do
      original_plan = itinerary.summaries.create!(kind: 'plan', response: '<p>Original plan</p>')
      allow(GptService).to receive(:plan).and_return(nil)

      expect { patch itinerary_path(itinerary) }.to not_change_credit

      expect(original_plan.reload.response).to eq('<p>Original plan</p>')
      expect(response).to redirect_to(itinerary_path(itinerary, tab: 'plan'))
    end

    it 'updates an existing plan in place and debits one credit on success' do
      original_plan = itinerary.summaries.create!(kind: 'plan', response: '<p>Original plan</p>')
      allow(GptService).to receive(:plan).and_return('<p>Updated plan</p>')

      expect { patch itinerary_path(itinerary) }.to change { user.reload.credit }.by(-1)

      expect(original_plan.reload.response).to eq('<p>Updated plan</p>')
      expect(itinerary.summaries.plan.count).to eq(1)
      expect(response).to redirect_to(itinerary_path(itinerary, tab: 'plan'))
    end

    it 'does not generate or debit a plan for another user’s itinerary' do
      another_itinerary = create(:itinerary)
      expect(GptService).not_to receive(:plan)

      patch itinerary_path(another_itinerary)

      expect(response).to redirect_to(itineraries_path)
    end
  end

  def not_change_credit
    change { user.reload.credit }.by(0)
  end
end
