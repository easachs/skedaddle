# frozen_string_literal: true

class ContactController < ApplicationController
  include Throttled

  throttle to: 5, within: 1.hour, only: :create

  def new
    @contact = Contact.new(name: current_user&.username, email: current_user&.email)
  end

  def create
    @contact = Contact.new(params.require(:contact).permit(:name, :email, :message))
    return render :new, status: :unprocessable_content unless @contact.valid?

    ContactMailer.email(@contact).deliver_now
    redirect_to received_path, status: :see_other
  end

  def received; end
end
