# frozen_string_literal: true

class ErrorsController < ApplicationController
  def not_found = render(status: :not_found)
  def internal_error = render(status: :internal_server_error)
  def unprocessable = redirect_with_message
end
