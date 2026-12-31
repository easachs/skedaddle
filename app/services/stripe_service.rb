# frozen_string_literal: true

class StripeService
  # Checkout mode => the environment variable holding its price id
  PRICES = { 'payment' => 'STRIPE_CREDITS_ID', 'subscription' => 'STRIPE_SUBSCRIPTION_ID' }.freeze

  def self.checkout(user:, mode:, root_url:)
    mode = 'payment' unless PRICES.key?(mode)

    Stripe::Checkout::Session.create(
      mode:,
      line_items: [{ price: ENV.fetch(PRICES[mode], nil), quantity: 1 }],
      success_url: URI.join(root_url, '?success=true').to_s,
      cancel_url: URI.join(root_url, '?success=false').to_s,
      customer_email: user.email,
      client_reference_id: user.id
    )
  end
end
