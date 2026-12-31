# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sharing a trip', type: :request do
  let(:itinerary) { create(:itinerary) }
  let(:friend) { create(:user) }

  def share!(**changes)
    itinerary.share!
    itinerary.update!(changes)
    itinerary.share_token
  end

  it 'turns a link on and off' do
    sign_in itinerary.user
    post itinerary_share_path(itinerary)
    token = itinerary.reload.share_token
    expect(token).to be_present

    delete itinerary_share_path(itinerary)
    sign_out itinerary.user
    get shared_trip_path(token)
    expect(response).to redirect_to(root_path)
  end

  it 'lets the owner decide whether people can join' do
    share!
    sign_in itinerary.user
    patch itinerary_share_path(itinerary), params: { open_to_editors: '1' }
    expect(itinerary.reload).to be_open_to_editors

    patch itinerary_share_path(itinerary), params: { open_to_editors: '0' }
    expect(itinerary.reload).not_to be_open_to_editors
  end

  it 'shows the plan to anyone, without controls, and asks search engines to look away' do
    create(:stop, itinerary:, title: 'Sunrise hike', note: 'Bring snacks')
    get shared_trip_path(share!)

    expect(response.body).to include('Sunrise hike', 'Bring snacks', 'noindex')
    assert_select "form[action^='#{itinerary_path(itinerary)}']", count: 0
    assert_select 'form', text: /Join/, count: 0
  end

  it 'only lets people join when the owner allows it' do
    token = share!
    sign_in friend
    post join_shared_trip_path(token)
    expect(friend.trips).to be_empty

    itinerary.update!(open_to_editors: true)
    2.times { post join_shared_trip_path(token) }
    expect(friend.trips).to eq([itinerary])
    expect(response).to redirect_to(itinerary_path(itinerary))
  end

  it 'copies a trip into your own account' do
    create(:stop, itinerary:, title: 'Sunrise hike')
    token = share!
    sign_in friend
    post copy_shared_trip_path(token)

    copy = friend.itineraries.sole
    expect(response).to redirect_to(itinerary_path(copy))
    expect(copy.stops.sole.title).to eq('Sunrise hike')
  end

  it 'lets editors leave, and owners remove them' do
    leaver, removed = Array.new(2) { itinerary.memberships.create!(user: create(:user)) }
    sign_in leaver.user
    delete itinerary_membership_path(itinerary, removed)
    expect(itinerary.memberships.count).to eq(2)

    delete itinerary_membership_path(itinerary, leaver)
    sign_in itinerary.user
    delete itinerary_membership_path(itinerary, removed)
    expect(itinerary.memberships.count).to eq(0)
  end
end
