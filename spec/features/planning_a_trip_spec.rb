# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Planning a trip' do
  it 'goes from a search to a saved trip', vcr: 'denver_search' do
    sign_in_with_google
    search_denver
    expect(page).to have_css('h2', text: 'Denver')

    perform_enqueued_jobs { click_on 'Save this trip' }
    expect(page).to have_css('h1', text: 'Denver')

    click_on 'Places'
    expect(page).to have_content('The Denver Central Market').and have_content('Bear Creek Regional Park')

    click_on 'Guide'
    expect(page).to have_content('Denver International Airport').and have_css('#info .prose-trip h3')
  end

  it 'explains when a place cannot be found', vcr: 'bad_geocode' do
    visit root_path
    fill_in 'Where to?', with: 'Nonexistent'
    click_on 'Skedaddle'

    expect(page).to have_content("We couldn't find that place.").and have_field('Where to?', with: 'Nonexistent')
  end

  describe 'with a saved trip' do
    let(:user) { create(:user) }
    let(:itinerary) { create(:itinerary, user:) }
    let!(:museum) { create(:place, itinerary:, name: 'Art Museum') }

    before do
      sign_in user
      visit itinerary_path(itinerary)
    end

    it 'schedules a saved place by name, and anything else as typed' do
      within('#add_to_day_2') do
        fill_in 'Add to day 2', with: 'Art Museum'
        click_on 'Add to day 2'
      end
      within('#add_to_day_1') do
        fill_in 'Add to day 1', with: 'Lunch with Sam'
        click_on 'Add to day 1'
      end

      expect(museum.stops.sole.day).to eq(2)
      within('#day_1') { expect(page).to have_content('Lunch with Sam') }
      within('#day_2') { expect(page).to have_content('Art Museum') }
    end

    it 'edits and removes a stop' do
      stop = create(:stop, itinerary:, title: 'Lunch', generated: true)
      visit itinerary_path(itinerary)
      within("#stop_#{stop.id}") do
        find('summary', text: 'Edit').click
        fill_in 'Time', with: '12:30'
        fill_in 'Note', with: 'Table for two'
        select 'Day 3', from: 'Day'
        click_on 'Save'
      end

      within('#day_3') { expect(page).to have_content('12:30 PM').and have_content('Table for two') }
      click_on 'Remove Lunch from day 3'
      expect(page).to have_no_content('Table for two')
    end

    it 'favorites and removes a place, staying on the same tab' do
      click_on 'Places'
      click_on 'Favorite Art Museum'
      expect(museum.reload).to be_favorited
      expect(page).to have_current_path(itinerary_path(itinerary, tab: 'places'))

      click_on 'Remove Art Museum'
      expect(page).to have_content('No places saved yet.')
    end

    it 'keeps a packing list' do
      click_on 'Packing'
      fill_in 'Add to packing list', with: 'Lucky hat'
      click_on 'Add'
      click_on 'Suggest things to bring'

      expect(page).to have_content('Lucky hat').and have_content('Phone charger').and have_content('0 of 7 packed')
      click_on 'Remove Lucky hat'
      expect(page).to have_no_content('Lucky hat')
    end

    it 'changes dates, and explains when they do not work' do
      find('summary', text: 'Change dates').click
      fill_in 'To', with: itinerary.start_date - 1
      click_on 'Save dates'
      expect(page).to have_content("End date can't be before the start date")

      find('summary', text: 'Change dates').click
      fill_in 'To', with: itinerary.start_date
      click_on 'Save dates'
      expect(page).to have_css('#day_1').and have_no_css('#day_2')
    end

    it 'offers a top-up instead of a draft when credit runs out' do
      user.update!(credit: 0)
      visit itinerary_path(itinerary)
      expect(page).to have_button('Get 10 credits').and have_no_button('Draft my days')
    end
  end
end
