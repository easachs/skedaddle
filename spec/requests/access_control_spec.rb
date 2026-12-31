# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Access control', type: :request do
  let(:itinerary) { create(:itinerary) }
  let!(:place) { create(:place, itinerary:) }
  let!(:stop) { create(:stop, itinerary:) }
  let!(:item) { itinerary.packing_items.create!(content: 'Socks') }

  # Everything that changes a trip, as [verb, path, params]
  let(:edits) do
    [[:patch, itinerary_path(itinerary), { itinerary: { end_date: itinerary.start_date } }],
     [:post, itinerary_places_path(itinerary), { kind: 'Museums' }],
     [:patch, itinerary_place_path(itinerary, place), { place: { favorited: true } }],
     [:post, itinerary_stops_path(itinerary), { stop: { day: 1, title: 'Gatecrash' } }],
     [:patch, itinerary_stop_path(itinerary, stop), { stop: { title: 'Changed' } }],
     [:patch, itinerary_schedule_path(itinerary), { day: 2, stop_ids: [stop.id] }],
     [:post, itinerary_packing_items_path(itinerary), { suggest: true }],
     [:patch, itinerary_packing_item_path(itinerary, item), { packing_item: { packed: '1' } }],
     [:post, itinerary_summaries_path(itinerary), { kind: 'plan' }],
     [:delete, itinerary_packing_item_path(itinerary, item), {}],
     [:delete, itinerary_stop_path(itinerary, stop), {}],
     [:delete, itinerary_place_path(itinerary, place), {}]]
  end
  let(:owner_only) do
    [[:post, itinerary_share_path(itinerary), {}], [:patch, itinerary_share_path(itinerary), { open_to_editors: '1' }],
     [:delete, itinerary_share_path(itinerary), {}], [:delete, itinerary_path(itinerary), {}]]
  end

  # What a trip looks like in the database, to notice any change at all
  def state
    trip = Itinerary.find_by(id: itinerary.id)
    trip && [trip, *trip.places.order(:id), *trip.stops, *trip.packing_items, *trip.summaries].map(&:attributes)
  end

  def expect_no_change(requests)
    before = state
    requests.each do |verb, path, params|
      public_send(verb, path, params:)
      expect(response).to have_http_status(:redirect), "#{verb} #{path} was not turned away"
      expect(state).to eq(before), "#{verb} #{path} changed the trip"
    end
    expect(enqueued_jobs.pluck(:job)).not_to include(FindPlacesJob, WriteSummaryJob)
  end

  it 'keeps visitors out' do
    get itinerary_path(itinerary)
    expect(response).to redirect_to(new_user_session_path)
    expect_no_change(edits + owner_only)
  end

  it 'keeps other people out' do
    sign_in create(:user)
    get itinerary_path(itinerary)
    expect(response).to redirect_to(itineraries_path)
    expect_no_change(edits + owner_only)
  end

  it 'lets editors change the trip, but not share or delete it' do
    editor = create(:user)
    itinerary.memberships.create!(user: editor)
    sign_in editor

    expect_no_change(owner_only)
    edits.each do |verb, path, params|
      expect { public_send(verb, path, params:) }.to(change { state }, "#{verb} #{path} did nothing")
    end
  end

  it 'lets the owner do everything' do
    sign_in itinerary.user
    edits.each { |verb, path, params| expect { public_send(verb, path, params:) }.to(change { state }) }

    delete itinerary_path(itinerary)
    expect(Itinerary.exists?(itinerary.id)).to be(false)
  end

  it "does not reach another trip's contents through your own" do
    mine = create(:itinerary)
    sign_in mine.user

    patch itinerary_stop_path(mine, stop), params: { stop: { title: 'Changed' } }
    delete itinerary_place_path(mine, place)
    post itinerary_stops_path(mine), params: { stop: { day: 1, place_id: place.id } }

    expect(stop.reload.title).not_to eq('Changed')
    expect(Place.exists?(place.id)).to be(true)
    expect(mine.stops).to be_empty
  end

  it 'hides draft posts, and comments on them' do
    draft = create(:post, title: 'Unfinished', published: false)
    get post_path(draft)
    expect(response).to redirect_to(root_path)

    sign_in create(:user)
    expect { post post_comments_path(draft), params: { comment: { content: 'First!' } } }.not_to change(Comment, :count)
  end

  it 'takes comments from people who are signed in' do
    discover = create(:post)
    comment = { comment: { content: 'Loved it' } }
    expect { post post_comments_path(discover), params: comment }.not_to change(Comment, :count)

    sign_in create(:user)
    post post_comments_path(discover), params: comment
    get post_path(discover)
    expect(response.body).to include('Loved it')

    expect { post post_comments_path(discover), params: { comment: { content: '' } } }.not_to change(Comment, :count)
  end

  it 'only lets people delete their own comments' do
    comment = create(:post).comments.create!(user: create(:user), content: 'Hi')
    sign_in create(:user)
    delete post_comment_path(comment.post, comment)
    expect(Comment.exists?(comment.id)).to be(true)

    sign_in comment.user
    delete post_comment_path(comment.post, comment)
    expect(Comment.exists?(comment.id)).to be(false)
  end
end
