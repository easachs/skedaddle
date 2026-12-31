# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Stripe', type: :request do
  let(:secret) { 'whsec_test_secret' }
  let(:user) { create(:user, credit: 1) }

  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with('STRIPE_SIGNING_SECRET').and_return(secret)
  end

  def event(type, object)
    { id: 'evt_1', object: 'event', type:, data: { object: } }.to_json
  end

  def completed_checkout(**attributes)
    event('checkout.session.completed',
          { id: 'cs_1', object: 'checkout.session', mode: 'payment', amount_total: 499,
            client_reference_id: user.id.to_s, customer_email: user.email, **attributes })
  end

  def deliver(payload, signed_with: secret)
    time = Time.zone.now
    signature = Stripe::Webhook::Signature.compute_signature(time, payload, signed_with)
    post webhooks_path, params: payload,
                        headers: { 'CONTENT_TYPE' => 'application/json',
                                   'HTTP_STRIPE_SIGNATURE' => "t=#{time.to_i},v1=#{signature}" }
  end

  describe 'webhooks' do
    it 'rejects unsigned events' do
      post webhooks_path, params: completed_checkout, headers: { 'CONTENT_TYPE' => 'application/json' }

      expect(response).to have_http_status(:bad_request)
      expect(user.reload.credit).to eq(1)
    end

    it 'rejects events signed with the wrong secret' do
      deliver(completed_checkout, signed_with: 'whsec_wrong')

      expect(response).to have_http_status(:bad_request)
      expect(user.reload.credit).to eq(1)
    end

    it 'adds credit for a completed payment' do
      deliver(completed_checkout)

      expect(response).to have_http_status(:ok)
      expect(user.reload.credit).to eq(11)
      expect(user.payments.sole).to have_attributes(payment_id: 'cs_1', amount: 499, payment_type: 'onetime')
    end

    it 'credits a redelivered event only once' do
      2.times { deliver(completed_checkout) }

      expect(response).to have_http_status(:ok)
      expect(user.reload.credit).to eq(11)
      expect(user.payments.count).to eq(1)
    end

    it 'follows a subscription through its life' do
      deliver(completed_checkout(mode: 'subscription', amount_total: 299, subscription: 'sub_1'))
      expect(user.reload).to have_attributes(subscribed: true, subscription_id: 'sub_1', credit: 1)

      deliver(event('customer.subscription.updated',
                    { id: 'sub_1', object: 'subscription', cancel_at_period_end: true }))
      expect(user.reload).to have_attributes(subscribed: true, canceled: true)

      deliver(event('customer.subscription.updated',
                    { id: 'sub_1', object: 'subscription', cancel_at_period_end: false }))
      expect(user.reload).to have_attributes(subscribed: true, canceled: false)

      deliver(event('customer.subscription.deleted', { id: 'sub_1', object: 'subscription' }))
      expect(user.reload).to have_attributes(subscribed: false, canceled: false)
    end
  end

  describe 'checkout' do
    before do
      sign_in user
      allow(Stripe::Checkout::Session).to receive(:create)
        .and_return(Stripe::Checkout::Session.construct_from(url: 'https://checkout.stripe.com/c/pay'))
    end

    it 'bills the signed-in user, whatever the request says' do
      post checkout_path(mode: 'payment', email: 'someone@else.test')

      expect(response).to redirect_to('https://checkout.stripe.com/c/pay')
      expect(Stripe::Checkout::Session).to have_received(:create)
        .with(hash_including(customer_email: user.email, client_reference_id: user.id, mode: 'payment'))
    end

    it 'falls back to a one-off payment for an unknown mode' do
      post checkout_path(mode: 'setup')

      expect(Stripe::Checkout::Session).to have_received(:create).with(hash_including(mode: 'payment'))
    end
  end

  describe 'managing a subscription' do
    before { sign_in user }

    it 'cancels, and changes its mind' do
      allow(Stripe::Subscription).to receive(:update)
      user.update!(subscribed: true, subscription_id: 'sub_1')

      post cancel_path
      expect(user.reload).to be_canceled
      post resub_path
      expect(user.reload).not_to be_canceled
    end

    it 'says so when there is nothing to cancel' do
      post cancel_path
      expect(flash[:error]).to include('could not cancel')
    end
  end
end
