# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GptService do
  it 'writes about a place, as HTML' do
    request = stub_openai("### History\n\nDenver has a long history.").with do |sent|
      payload = JSON.parse(sent.body)
      expect(payload).to include('model' => 'gpt-6-luna', 'reasoning_effort' => 'none')
      expect(payload['messages'].last).to eq('role' => 'user', 'content' => 'Denver')
    end

    expect(described_class.info('Denver')).to include('<h3>History</h3>', '<p>Denver has a long history.</p>')
    expect(request).to have_been_requested.once
  end

  it 'drafts a plan as data, with an HTML overview' do
    stub_openai({ overview: 'Off *we* go!',
                  days: [{ stops: [{ place_id: 1, title: 'A', time: '09:00', note: 'B' }] }] }.to_json)
    plan = described_class.plan('Plan 1 day')

    expect(plan[:overview]).to eq("<p>Off <em>we</em> go!</p>\n")
    expect(plan[:days].sole[:stops].sole).to include(place_id: 1, time: '09:00')
  end

  it 'does not ask about nothing' do
    expect(described_class.plan('')).to be_nil
    expect(a_request(:post, openai_url)).not_to have_been_made
  end

  it 'drops raw HTML and unsafe links' do
    stub_openai("[Guide](https://example.com/guide) and [bad](javascript:void%280%29).\n\n<script>/* test */</script>")
    content = Nokogiri::HTML.fragment(described_class.info('Denver'))

    expect(content.css('a').pluck('href')).to eq(['https://example.com/guide'])
    expect(content.css('script')).to be_empty
  end

  it 'gives up on truncated, empty and malformed answers' do
    stub_openai('Denver is', finish_reason: 'length')
    expect(described_class.info('Denver')).to be_nil

    stub_openai(' ')
    expect(described_class.info('Denver')).to be_nil

    stub_openai('{"overview":')
    expect(described_class.plan('Plan 1 day')).to be_nil
  end

  it 'gives up on provider errors without logging what they said' do
    stub_request(:post, openai_url).to_return(status: 401, body: 'sensitive details')
    allow(Rails.logger).to receive(:warn)

    expect(described_class.info('Denver')).to be_nil
    expect(Rails.logger).not_to have_received(:warn).with(/sensitive/)
  end
end
