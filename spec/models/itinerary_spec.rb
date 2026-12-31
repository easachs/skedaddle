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
require 'rails_helper'

RSpec.describe Itinerary do
  let(:itinerary) { create(:itinerary) }

  describe 'validations' do
    %i[search city lat lon start_date end_date].each do |attribute|
      it { is_expected.to validate_presence_of(attribute) }
    end

    it 'cannot end before it starts' do
      itinerary.end_date = itinerary.start_date - 1
      expect(itinerary).not_to be_valid
      expect(itinerary.errors.full_messages).to eq(["End date can't be before the start date"])
    end

    it 'cannot run longer than a month' do
      itinerary.end_date = itinerary.start_date + 30
      expect(itinerary).not_to be_valid
    end

    it 'still lets an old, overlong trip change in other ways' do
      itinerary.update_columns(end_date: itinerary.start_date + 90)
      expect(itinerary.reload.update(open_to_editors: true)).to be(true)
    end
  end

  describe 'relations' do
    it { is_expected.to belong_to(:user) }

    %i[places stops packing_items summaries memberships].each do |association|
      it { is_expected.to have_many(association).dependent(:destroy) }
    end
  end

  it 'counts both its first and last day' do
    trip = build(:itinerary, start_date: '2027-05-01', end_date: '2027-05-03')
    expect(trip.length).to eq(3)
    expect(trip.date_of(3)).to eq(Date.new(2027, 5, 3))
  end

  it 'lists the next trip first and past trips last' do
    user = create(:user)
    trip = ->(from) { create(:itinerary, user:, start_date: Date.current + from, end_date: Date.current + from + 1) }
    long_ago, later, recent, soon = [-90, 60, -30, 5].map(&trip)

    expect(user.itineraries.upcoming_first).to eq([soon, later, recent, long_ago])
  end

  describe '#add_places' do
    it 'skips places it already has, and repeats within a batch' do
      create(:place, itinerary:, name: 'Union Station')
      itinerary.add_places(['Union Station', 'City Park', 'City Park'].map do |name|
        build(:place, name:, itinerary: nil)
      end)

      expect(itinerary.places.pluck(:name)).to contain_exactly('Union Station', 'City Park')
    end
  end

  describe '#find_places_later' do
    it 'counts the searches it is waiting on' do
      expect { itinerary.find_places_later(%w[trails Museums], distance: 5) }
        .to have_enqueued_job(FindPlacesJob).with(itinerary, 'Museums', { distance: 5 })

      expect(itinerary.reload).to be_finding_places
    end

    it 'stops waiting for searches that never came back' do
      itinerary.update_columns(pending_searches: 1, updated_at: 5.minutes.ago)
      expect(itinerary).not_to be_finding_places
    end
  end

  describe '#write_later' do
    it 'asks only once while a summary is being written' do
      expect { 2.times { itinerary.write_later(:plan, itinerary.user) } }.to have_enqueued_job(WriteSummaryJob).once
    end

    it 'asks again when the first attempt went missing' do
      itinerary.write_later(:plan, itinerary.user)
      itinerary.summaries.plan.sole.update_columns(updated_at: 10.minutes.ago)

      expect { itinerary.write_later(:plan, itinerary.user) }.to have_enqueued_job(WriteSummaryJob).once
    end

    it 'needs credit' do
      itinerary.user.update!(credit: 0)
      expect { itinerary.write_later(:plan, itinerary.user) }.not_to have_enqueued_job
    end
  end

  describe '#arrange_day' do
    it 'moves stops between days and puts them in order' do
      first, second, third = [1, 1, 2].map { |day| create(:stop, itinerary:, day:) }
      itinerary.arrange_day(2, [third, first].map { |stop| stop.id.to_s })

      expect(itinerary.stops.where(day: 2)).to eq([third, first])
      expect(itinerary.stops.where(day: 1)).to eq([second])
    end

    it 'uses the last day when the one asked for has just been removed' do
      stop = create(:stop, itinerary:)
      itinerary.arrange_day(9, [stop.id.to_s])
      expect(stop.reload.day).to eq(3)
    end

    it "ignores another trip's stops" do
      stranger = create(:stop)
      itinerary.arrange_day(2, [stranger.id.to_s])
      expect(stranger.reload.day).to eq(1)
    end
  end

  it 'keeps stops when it gets shorter' do
    stop = create(:stop, itinerary:, day: 3)
    itinerary.update!(end_date: itinerary.start_date + 1)
    expect(stop.reload.day).to eq(2)
  end

  it 'pins places that have coordinates, with the day they are planned for' do
    planned = create(:place, itinerary:, name: 'Art Museum')
    create(:place, itinerary:, name: 'Nowhere', lat: nil)
    create(:stop, itinerary:, place: planned, day: 2)

    expect(itinerary.pins).to contain_exactly(hash_including('name' => 'Art Museum', 'day' => 2))
  end

  it 'copies places, stops and summaries for someone else, but not its link' do
    itinerary.share!
    place = create(:place, itinerary:, favorited: true)
    create(:stop, itinerary:, place:, day: 2, title: nil)
    itinerary.summaries.create!(kind: :info, response: '<p>Hi</p>')
    copy = itinerary.reload.copy_for(create(:user))

    expect(copy.reload).to have_attributes(city: 'Denver', share_token: nil)
    expect(copy.places.sole).to have_attributes(name: place.name, favorited: true)
    expect(copy.stops.sole).to have_attributes(day: 2, place: copy.places.sole)
    expect(copy.info.response).to eq('<p>Hi</p>')
    expect(itinerary.places.count).to eq(1)
  end
end
