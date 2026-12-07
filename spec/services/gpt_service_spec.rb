# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

RSpec.describe GptService do
  let(:endpoint) { 'https://api.openai.com/v1/chat/completions' }
  let(:completion) do
    { finish_reason: 'stop', message: { content: "### History\n\nDenver has a long history." } }
  end

  it 'generates and formats a GPT-6 Luna Chat Completion' do
    request = stub_request(:post, endpoint).with do |request_body|
      payload = JSON.parse(request_body.body)
      expect(payload).to include('model' => 'gpt-6-luna', 'reasoning_effort' => 'none',
                                 'max_completion_tokens' => 4_096)
      expect(payload).not_to have_key('temperature')
      expect(payload.fetch('messages').last).to eq('role' => 'user', 'content' => 'Denver')
      true
    end.to_return(status: 200, body: { choices: [completion] }.to_json)

    expect(described_class.info('Denver')).to include('<h3>History</h3>', '<p>Denver has a long history.</p>')
    expect(request).to have_been_requested.once
  end

  it 'does not call OpenAI for a blank plan prompt' do
    expect(described_class.plan(nil)).to be_nil
    expect(described_class.plan(double(prompt: ''))).to be_nil
    expect(a_request(:post, endpoint)).not_to have_been_made
  end

  it 'filters raw HTML and unsafe links while rendering Markdown' do
    markdown = <<~MARKDOWN
      ### Denver

      [Visitor guide](https://example.com/guide) and [unsafe link](javascript:void%280%29).

      <script>/* test */</script>
    MARKDOWN
    stub_request(:post, endpoint).to_return(
      status: 200, body: { choices: [completion.merge(message: { content: markdown })] }.to_json
    )

    content = Nokogiri::HTML.fragment(described_class.info('Denver'))
    expect(content.at_css('h3').text).to eq('Denver')
    expect(content.css('a').map { |link| link['href'] }).to eq(['https://example.com/guide'])
    expect(content.css('script')).to be_empty
  end

  it 'handles provider errors without logging the response body' do
    stub_request(:post, endpoint).to_return(status: 401, body: 'provider error with sensitive details')
    allow(Rails.logger).to receive(:warn)

    expect(described_class.info('Denver')).to be_nil
    expect(Rails.logger).to have_received(:warn).with('OpenAI Chat Completions failed (HTTP 401)').once
  end

  it 'handles network timeouts' do
    stub_request(:post, endpoint).to_timeout

    expect(described_class.info('Denver')).to be_nil
  end

  it 'handles invalid JSON' do
    stub_request(:post, endpoint).to_return(status: 200, body: '<html>')

    expect(described_class.info('Denver')).to be_nil
  end

  it 'rejects a truncated completion' do
    stub_request(:post, endpoint).to_return(
      status: 200, body: { choices: [completion.merge(finish_reason: 'length')] }.to_json
    )

    expect(described_class.info('Denver')).to be_nil
  end

  it 'rejects empty output' do
    stub_request(:post, endpoint).to_return(
      status: 200, body: { choices: [completion.merge(message: { content: ' ' })] }.to_json
    )

    expect(described_class.info('Denver')).to be_nil
  end
end
