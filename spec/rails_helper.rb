# frozen_string_literal: true

require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
abort('The Rails environment is running in production mode!') if Rails.env.production?
require 'rspec/rails'
require 'webmock/rspec'
Rails.root.glob('spec/support/**/*.rb').each { |file| require file }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

# Find controls the way a screen reader would
Capybara.enable_aria_label = true

RSpec.configure do |config|
  config.fixture_paths = [Rails.root.join('spec/fixtures').to_s]
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.include Devise::Test::ControllerHelpers, type: :controller
  config.include Devise::Test::ControllerHelpers, type: :view
  config.include Devise::Test::IntegrationHelpers, type: :feature
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include ActiveJob::TestHelper
  config.include FeatureHelpers, type: :feature
  config.include ApiStubs
  config.include FactoryBot::Syntax::Methods
end

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end

VCR.configure do |config|
  config.cassette_library_dir = 'spec/fixtures/vcr_cassettes'
  config.hook_into :webmock
  # Recorded requests have placeholders for keys. Specs need some value there, but not a real one.
  %w[RAPID_API_KEY YELP_API_KEY GOOGLE_MAPS_KEY WEATHER_API_KEY OPENAI_KEY STRIPE_SECRET_KEY].each do |key|
    ENV[key] ||= "test_#{key.downcase}"
    config.filter_sensitive_data("<#{key}>") { ENV.fetch(key) }
  end
  config.configure_rspec_metadata!
end
