# frozen_string_literal: true

class ApplicationJob < ActiveJob::Base
  # The trip was deleted while the job was waiting, or working
  discard_on ActiveJob::DeserializationError, ActiveRecord::RecordNotFound
end
