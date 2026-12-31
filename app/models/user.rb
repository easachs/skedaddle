# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  admin                  :boolean          default(FALSE), not null
#  canceled               :boolean          default(FALSE), not null
#  credit                 :integer          default(10), not null
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  subscribed             :boolean          default(FALSE), not null
#  uid                    :string
#  username               :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  subscription_id        :string
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_subscription_id       (subscription_id) UNIQUE
#  index_users_on_uid                   (uid) UNIQUE
#
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: %i[google_oauth2]

  validates :email, :username, presence: true
  validates :credit, numericality: { greater_than_or_equal_to: 0 }
  has_many :itineraries, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :payments, dependent: :destroy

  def self.from_omniauth(response)
    find_or_create_by(uid: response[:uid]) do |user|
      user.uid       = response[:uid]
      user.username  = response[:info][:email].split('@').first
      user.email     = response[:info][:email]
      user.password  = Devise.friendly_token[0, 20]
    end
  end

  # Trips this user owns or was invited to edit
  def trips = Itinerary.visible_to(self)

  def credit_left? = subscribed? || credit.positive?

  def spend_credit!
    update!(credit: credit - 1) unless subscribed?
  end

  def add_credits(amount) = update!(credit: credit + amount)

  def cancel_subscription! = change_subscription(cancel: true)
  def resume_subscription! = change_subscription(cancel: false)

  private

  # Stripe's webhook will say the same in a moment, but the account page should be right straight away.
  def change_subscription(cancel:)
    return false if subscription_id.blank?

    Stripe::Subscription.update(subscription_id, cancel_at_period_end: cancel)
    update!(canceled: cancel)
  rescue Stripe::StripeError => e
    Rails.logger.error("Subscription change failed (#{e.class})")
    false
  end
end
