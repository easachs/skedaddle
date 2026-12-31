# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Background jobs', type: :job do
  let(:itinerary) { create(:itinerary) }
  let(:little_owl) { Place.new(name: 'Little Owl', group: 'restaurants', kind: 'Cafes') }

  describe FindPlacesJob do
    it 'saves what it finds and ticks off the search' do
      allow(PlaceFinder).to receive(:call).with('Cafes', near: itinerary, distance: 5).and_return([little_owl])
      itinerary.find_places_later(['Cafes'], distance: 5)
      perform_enqueued_jobs(only: described_class)

      expect(itinerary.reload.places.sole.name).to eq('Little Owl')
      expect(itinerary.pending_searches).to eq(0)
    end

    it 'ticks off the search even when it blows up' do
      allow(PlaceFinder).to receive(:call).and_raise('boom')
      itinerary.find_places_later(['Cafes'])

      expect { perform_enqueued_jobs(only: described_class) }.to raise_error('boom')
      expect(itinerary.reload.pending_searches).to eq(0)
    end

    it 'stops quietly if the trip is deleted while it searches' do
      itinerary.find_places_later(['Cafes'])
      allow(PlaceFinder).to receive(:call) { Itinerary.find(itinerary.id).destroy! && [little_owl] }

      expect { perform_enqueued_jobs(only: described_class) }.not_to raise_error
      expect(Place.where(name: 'Little Owl')).to be_empty
    end

    it 'does not mind if the trip is gone' do
      itinerary.find_places_later(['Cafes'])
      itinerary.destroy!
      expect { perform_enqueued_jobs(only: described_class) }.not_to raise_error
    end
  end

  describe GeneratePostsJob do
    it 'publishes the oldest draft' do
      draft = create(:post, city: 'Oslo', country: 'Norway', content: nil, published: false)
      allow(GptService).to receive(:blogpost).with('Oslo, Norway').and_return('<p>Fjords</p>')
      described_class.perform_now

      expect(draft.reload).to have_attributes(published: true, title: 'Discover Oslo', content: '<p>Fjords</p>')
    end

    it 'leaves the draft alone when nothing was written' do
      draft = create(:post, published: false)
      allow(GptService).to receive(:blogpost).and_return(nil)
      described_class.perform_now

      expect(draft.reload.published).to be(false)
    end
  end
end
