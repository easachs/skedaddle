# frozen_string_literal: true

module FeatureHelpers
  def mock_google(uid: '123456', email: 'johndoe@example.com')
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] =
      OmniAuth::AuthHash.new(provider: 'google_oauth2', uid:, info: { name: 'John Doe', email: })
  end

  def sign_in_with_google(**)
    mock_google(**)
    visit new_user_session_path
    click_on 'Continue with Google'
  end

  def search_denver
    visit root_path
    fill_in 'Where to?', with: 'Denver'
    TripSearch::DEFAULT_INTERESTS.each { |interest| uncheck interest }
    check 'Bakeries'
    click_on 'Skedaddle'
  end
end
