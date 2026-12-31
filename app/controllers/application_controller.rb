# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Redirection

  before_action :configure_devise_parameters, if: :devise_controller?

  rescue_from ActiveRecord::RecordNotFound do
    redirect_with_message(message: 'not_found', path: current_user ? itineraries_path : root_path)
  end

  protected

  def configure_devise_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username])
    devise_parameter_sanitizer.permit(:account_update, keys: [:username])
  end

  def authorize_admin
    redirect_with_message(message: 'no_access') unless current_user&.admin?
  end
end
