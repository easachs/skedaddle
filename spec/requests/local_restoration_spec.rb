# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Local restoration', type: :request do
  before do
    skip 'Run with bin/local spec to enable local restoration' unless Rails.configuration.x.local_restoration
  end

  %w[/ /test /users/sign_up /users/sign_in].each do |page|
    it "renders #{page} with locally served resources" do
      get page

      expect(response).to have_http_status(:ok)
      expect(response.headers['Content-Security-Policy']).to include("default-src 'self'")
      expect(response.body).not_to match(%r{googletagmanager\.com|maps\.googleapis\.com|/users/auth/google_oauth2})
    end
  end

  it 'blocks trip search before invoking providers' do
    expect(GeocodeFacade).not_to receive(:geocode)

    post '/itineraries/prepare', params: { search: 'Denver' }

    expect(response).to have_http_status(:service_unavailable)
  end

  it 'blocks Google OAuth and billing endpoints' do
    %w[/users/auth/google_oauth2 /checkout /cancel /resub /webhooks].each do |endpoint|
      expect { post endpoint }.to raise_error(ActionController::RoutingError)
    end
  end

  it 'supports local email and password registration and sign-in' do
    email = 'local-test@example.test'
    password = Devise.friendly_token

    post user_registration_path, params: {
      user: { username: 'local-test', email:, password:, password_confirmation: password }
    }
    expect(response).to redirect_to(root_path)
    expect(User.find_by(email:)).to be_present

    delete destroy_user_session_path
    expect(response).to redirect_to(root_path)

    post user_session_path, params: { user: { email:, password: } }
    expect(response).to redirect_to(root_path)

    get itineraries_path
    expect(response).to have_http_status(:ok)
  end
end
