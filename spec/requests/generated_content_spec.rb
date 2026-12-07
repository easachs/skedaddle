# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Rendering saved AI content', type: :request do
  include Devise::Test::IntegrationHelpers

  let(:stored_html) do
    <<~HTML
      <h3>Destination guide</h3>
      <p><em>Suggested</em> <strong>stops</strong></p>
      <ul><li>Visit the market</li></ul>
      <ol><li>Walk downtown</li></ol>
      <a href="https://example.com/guide" onclick="void(0)">Visitor guide</a>
      <a href="javascript:void(0)">Unsafe link</a>
      <script>/* test */</script>
    HTML
  end

  it 'sanitizes saved itinerary summaries and plans' do
    itinerary = create(:itinerary)
    sign_in itinerary.user
    itinerary.summaries.create!(kind: 'info', response: stored_html)
    itinerary.summaries.create!(kind: 'plan', response: stored_html)
    allow(WeatherFacade).to receive(:forecast).and_return([])

    get itinerary_path(itinerary)

    expect(response).to have_http_status(:ok)
    expect_sanitized_content('#info .gpt')
    expect_sanitized_content('#plan .gpt')
  end

  it 'sanitizes destination posts on public pages' do
    post = Post.create!(city: 'Denver', title: 'Discover Denver', content: stored_html, published: true)

    get post_path(post)

    expect(response).to have_http_status(:ok)
    expect_sanitized_content('.gpt')
  end

  it 'sanitizes destination posts in ActiveAdmin' do
    sign_in create(:user, admin: true)
    post = Post.create!(city: 'Denver', title: 'Discover Denver', content: stored_html)

    get admin_post_path(post)

    expect(response).to have_http_status(:ok)
    expect_sanitized_content('.row-content td')
  end

  def expect_sanitized_content(selector)
    assert_select selector, count: 1 do
      assert_select 'h3', text: 'Destination guide'
      assert_select 'p em', text: 'Suggested'
      assert_select 'p strong', text: 'stops'
      assert_select 'ul li', text: 'Visit the market'
      assert_select 'ol li', text: 'Walk downtown'
      assert_select 'a[href="https://example.com/guide"]', text: 'Visitor guide'
      assert_select 'script, [onclick], a[href^="javascript:"]', count: 0
    end
  end
end
