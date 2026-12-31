# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Itinerary generation', type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe 'saving a trip' do
    let(:search) do
      { search: 'Denver', start_date: '2027-05-01', end_date: '2027-05-03', interests: ['Museums'], budget: '1' }
    end

    before do
      stub_geocode
      allow(PlaceFinder).to receive(:call).and_return([])
    end

    it 'answers right away and does the slow parts afterwards' do
      expect { post itineraries_path, params: search }
        .to have_enqueued_job(FindPlacesJob).exactly(4).times.and have_enqueued_job(WriteSummaryJob).once

      expect(response).to redirect_to(user.itineraries.sole)
      expect(user.itineraries.sole).to have_attributes(city: 'Denver', length: 3)
    end

    it 'keeps the trip when the guide fails, with no debit' do
      allow(GptService).to receive(:info).and_return(nil)

      expect { perform_enqueued_jobs { post itineraries_path, params: search } }.not_to(change { user.reload.credit })
      expect(user.itineraries.sole.info).to be_failed
    end

    it 'debits one credit for a guide' do
      allow(GptService).to receive(:info).and_return('<p>Destination summary</p>')

      expect { perform_enqueued_jobs { post itineraries_path, params: search } }.to change { user.reload.credit }.by(-1)
    end

    it 'needs credit' do
      user.update!(credit: 0)
      expect { post itineraries_path, params: search }.not_to change(Itinerary, :count)
      expect(flash[:error]).to include('out of credit')
    end

    it 'sends a bad search back to be fixed' do
      post itineraries_path, params: search.merge(end_date: '2027-04-01')
      follow_redirect!
      expect(response.body).to include('before the start date')
    end
  end

  describe 'drafting a plan' do
    let(:itinerary) { create(:itinerary, user:) }
    let(:draft) do
      { overview: '<p>Fun</p>',
        days: [{ stops: [{ place_id: nil, title: 'Union Station', time: '09:00', note: '' }] }] }
    end

    def draft! = perform_enqueued_jobs { post itinerary_summaries_path(itinerary, kind: 'plan') }

    it 'schedules the draft and debits one credit' do
      allow(GptService).to receive(:plan).and_return(draft)

      expect { draft! }.to change { user.reload.credit }.by(-1)
      expect(itinerary.stops.sole.name).to eq('Union Station')
      expect(itinerary.plan.response).to eq('<p>Fun</p>')
    end

    it 'keeps the last plan and the credit when drafting fails' do
      allow(GptService).to receive(:plan).and_return(draft, nil)
      draft!

      expect { draft! }.not_to(change { user.reload.credit })
      expect(itinerary.stops.reload.sole.name).to eq('Union Station')
      expect(itinerary.plan).to have_attributes(status: 'failed', response: '<p>Fun</p>')

      get itinerary_path(itinerary)
      expect(response.body).to include('no credit was used')
    end

    it 'turns away unknown kinds' do
      expect { post itinerary_summaries_path(itinerary, kind: 'novel') }.not_to change(Summary, :count)
    end
  end

  it 'exports a calendar' do
    itinerary = create(:itinerary, user:)
    get itinerary_path(itinerary, format: :ics)

    expect(response.media_type).to eq('text/calendar')
    expect(response.headers['Content-Disposition']).to include('denver.ics')
  end
end
