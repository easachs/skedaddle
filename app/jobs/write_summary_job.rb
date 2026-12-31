# frozen_string_literal: true

class WriteSummaryJob < ApplicationJob
  def perform(summary, author) = summary.write!(author)
end
