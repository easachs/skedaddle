# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :configure_devise_parameters, if: :devise_controller?

  rescue_from ActiveRecord::RecordNotFound do
    redirect_with_message(message: 'not_found', path: current_user ? itineraries_path : root_path)
  end

  private

  def redirect_with_message(message: 'something', path: root_path)
    redirect_to path, status: :see_other, flash: { error: t("flash.messages.#{message}") }
  end

  def configure_devise_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username])
    devise_parameter_sanitizer.permit(:account_update, keys: [:username])
  end

  def authorize_admin
    redirect_with_message(message: 'no_access') unless current_user&.admin?
  end
end
