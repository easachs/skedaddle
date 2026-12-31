# frozen_string_literal: true

class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def receive
    event = Stripe::Webhook.construct_event(request.body.read, request.headers['Stripe-Signature'].to_s,
                                            ENV.fetch('STRIPE_SIGNING_SECRET'))
    ProcessStripeWebhooksJob.perform_now(event)

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError => e
    Rails.logger.warn("Rejected Stripe webhook (#{e.class})")
    head :bad_request
  end
end
