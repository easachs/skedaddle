# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Signing in' do
  it 'works with Google, and signs out again' do
    sign_in_with_google
    expect(page).to have_content('Where to next, johndoe?')

    click_on 'Sign out'
    expect(page).to have_link('Sign in')
  end

  it 'explains what is wrong when Google sends an unusable account' do
    sign_in_with_google(uid: '234567', email: '')
    expect(page).to have_current_path(new_user_registration_path).and have_content("Email can't be blank")
  end

  it 'does not take over an existing account with the same email' do
    create(:user, email: 'johndoe@example.com')
    sign_in_with_google
    expect(page).to have_content('Email has already been taken')
  end

  it 'explains a wrong password' do
    visit new_user_session_path
    fill_in 'Email', with: 'nobody@example.test'
    fill_in 'Password', with: 'nope'
    click_on 'Sign in', class: 'btn-primary'
    expect(page).to have_content('Invalid Email or password.')
  end

  it 'returns to the search someone was looking at' do
    stub_geocode
    visit new_itinerary_path(search: 'Denver', interests: ['Museums'])
    sign_in_with_google

    expect(page).to have_button('Save this trip').and have_checked_field('Museums')
  end
end
