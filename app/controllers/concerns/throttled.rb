# frozen_string_literal: true

# Anyone can search without an account, and searches cost money past the free tiers. Rails 7.2's rate_limit does this
# too, so swap it in after upgrading.
module Throttled
  extend ActiveSupport::Concern

  class_methods do
    def throttle(to:, within:, **)
      before_action(**) do
        count = Rails.cache.increment("throttle/#{controller_path}/#{request.remote_ip}", 1, expires_in: within)
        head :too_many_requests if count.to_i > to
      end
    end
  end
end
