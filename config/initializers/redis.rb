# frozen_string_literal: true

$redis = Redis.new(url: ENV.fetch('REDIS_URL', nil)) unless Rails.configuration.x.local_restoration
