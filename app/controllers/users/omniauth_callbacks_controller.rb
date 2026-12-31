# frozen_string_literal: true

module Users
  class OmniauthCallbacksController < Devise::OmniauthCallbacksController
    def google_oauth2
      user = User.from_omniauth(request.env['omniauth.auth'])
      return sign_in_and_redirect(user, event: :authentication) if user.persisted?

      redirect_to new_user_registration_url, flash: { error: user.errors.full_messages.to_sentence }
    end
  end
end
