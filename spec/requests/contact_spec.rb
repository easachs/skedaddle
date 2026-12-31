# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Contact form', type: :request do
  let(:mail) { ActionMailer::Base.deliveries.last }

  it 'renders exactly the fields a message needs' do
    get contact_path

    assert_select 'form[action=?]', contact_path do
      %w[name email message].each { |field| assert_select '[name=?]', "contact[#{field}]" }
    end
  end

  it 'emails the message with a reply-to address' do
    post contact_path, params: { contact: { name: 'Ada', email: 'ada@example.test', message: 'Hello there' } }

    expect(response).to redirect_to(received_path)
    expect(mail.reply_to).to eq(['ada@example.test'])
    expect(mail.text_part.body.to_s).to include('Ada', 'Hello there')
  end

  it 'does not send an incomplete message' do
    expect { post contact_path, params: { contact: { name: 'Ada', email: 'nope', message: '' } } }
      .not_to(change { ActionMailer::Base.deliveries.count })
  end
end
