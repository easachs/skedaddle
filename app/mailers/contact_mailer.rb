# frozen_string_literal: true

class ContactMailer < ApplicationMailer
  def email(contact)
    @contact = contact
    mail(to: self.class.default[:from], reply_to: contact.email, subject: t('mailers.contact.subject'))
  end
end
