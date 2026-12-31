# frozen_string_literal: true

class StripeController < ApplicationController
  before_action :authenticate_user!

  def checkout
    session = StripeService.checkout(user: current_user, mode: params[:mode], root_url:)
    redirect_to session.url, allow_other_host: true
  end

  def cancel
    redirect_with_message(message: current_user.cancel_subscription! ? 'canceled' : 'cancel_error')
  end

  def resub
    redirect_with_message(message: current_user.resume_subscription! ? 'resubbed' : 'resub_error')
  end
end
