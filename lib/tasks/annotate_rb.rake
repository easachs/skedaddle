# frozen_string_literal: true

# Updates the schema comments in models, specs and factories after a migration.
# Settings are in .annotaterb.yml.
if Rails.env.development? && ENV['ANNOTATERB_SKIP_ON_DB_TASKS'].nil?
  require 'annotate_rb'

  AnnotateRb::Core.load_rake_tasks
end
