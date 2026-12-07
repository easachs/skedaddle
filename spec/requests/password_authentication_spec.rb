# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Password authentication', type: :request do
  it 'registers a user who can sign out and sign back in with email and password' do
    email = 'local-test@example.test'
    password = Devise.friendly_token

    post user_registration_path, params: {
      user: { username: 'local-test', email:, password:, password_confirmation: password }
    }
    expect(response).to redirect_to(root_path)
    expect(User.find_by(email:)).to be_present

    delete destroy_user_session_path
    expect(response).to redirect_to(root_path)
    get itineraries_path
    expect(response).to redirect_to(new_user_session_path)

    post user_session_path, params: { user: { email:, password: } }
    expect(response).to redirect_to(itineraries_path)

    get itineraries_path
    expect(response).to have_http_status(:ok)
  end
end
