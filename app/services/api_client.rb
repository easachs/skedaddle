# frozen_string_literal: true

# What every JSON API here has in common: short timeouts, parsed bodies, and nil instead of an exception when the
# provider lets us down. Only good answers are cached. Failures are logged without URLs or bodies, which can hold keys.
class ApiClient
  class << self
    private

    def json
      body = yield.body
      body if body.is_a?(Hash)
    rescue Faraday::Error => e
      Rails.logger.warn("#{name} failed (#{[e.class, e.response_status].compact.join(' ')})")
      nil
    end

    def cached_json(*key, expires_in: 1.hour, &request)
      Rails.cache.fetch([name, *key], expires_in:, skip_nil: true) { json(&request) }
    end

    def connect(url, timeout: 10, **options)
      Faraday.new(url, request: { open_timeout: 3, timeout: }, **options) do |conn|
        conn.request :json
        conn.response :json, parser_options: { symbolize_names: true }, content_type: nil
        conn.response :raise_error
      end
    end
  end
end
