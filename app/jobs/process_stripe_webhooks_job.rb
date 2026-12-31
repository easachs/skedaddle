# frozen_string_literal: true

class ProcessStripeWebhooksJob < ApplicationJob
  CREDITS_PER_PAYMENT = 10

  queue_as :default

  def perform(event)
    case event.type
    when 'checkout.session.completed' then checkout_completed(event.data.object)
    when 'customer.subscription.updated' then subscription_updated(event.data.object)
    when 'customer.subscription.deleted' then subscription_ended(event.data.object)
    end
  end

  private

  # Stripe redelivers events, so the unique payment_id makes sure each checkout only counts once.
  def checkout_completed(session)
    user = User.find_by(id: session.client_reference_id)
    return unless user

    subscription = session.mode == 'subscription'
    user.with_lock do
      next if user.payments.exists?(payment_id: session.id)

      user.payments.create!(payment_id: session.id, amount: session.amount_total,
                            payment_type: subscription ? 'subscription' : 'onetime')
      if subscription
        user.update!(subscribed: true, canceled: false, subscription_id: session.subscription)
      else
        user.add_credits(CREDITS_PER_PAYMENT)
      end
    end
  end

  def subscription_updated(subscription)
    subscriber(subscription)&.update!(subscribed: true, canceled: subscription.cancel_at_period_end)
  end

  def subscription_ended(subscription)
    subscriber(subscription)&.update!(subscribed: false, canceled: false)
  end

  def subscriber(subscription) = User.find_by(subscription_id: subscription.id)
end
