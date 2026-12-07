# frozen_string_literal: true

class GptService
  class << self
    def plan(itinerary) = format_response(PLAN_ROLE, itinerary&.prompt)
    def info(city) = format_response(INFO_ROLE, city)
    def blogpost(city) = format_response(BLOGPOST_ROLE, city)

    private

    def format_response(role, input)
      return if input.blank?

      response = fetch_gpt(role, input)
      unless response.success?
        Rails.logger.warn("OpenAI Chat Completions failed (HTTP #{response.status})")
        return
      end

      payload = JSON.parse(response.body, symbolize_names: true)
      choice = payload.dig(:choices, 0) if payload.is_a?(Hash)
      content = choice.dig(:message, :content) if choice.is_a?(Hash) && choice[:finish_reason] == 'stop'
      return formatted(content) if content.is_a?(String) && content.present?

      Rails.logger.warn('OpenAI Chat Completions returned no usable output')
      nil
    rescue Faraday::Error, JSON::ParserError, TypeError => e
      Rails.logger.warn("OpenAI Chat Completions failed (#{e.class})")
      nil
    end

    def fetch_gpt(role, prompt)
      conn.post('v1/chat/completions') do |route|
        route.body = { model: 'gpt-6-luna',
                       messages: [{ role: 'system', content: role },
                                  { role: 'user', content: prompt }],
                       reasoning_effort: 'none',
                       max_completion_tokens: 4_096 }.to_json
      end
    end

    def formatted(response)
      renderer = Redcarpet::Render::HTML.new(filter_html: true, hard_wrap: true, safe_links_only: true)
      markdown = Redcarpet::Markdown.new(renderer)
      markdown.render(response)
    end

    def conn
      Faraday.new(url: 'https://api.openai.com', request: { open_timeout: 5, timeout: 30 }) do |route|
        route.headers['Authorization'] = "Bearer #{ENV.fetch('OPENAI_KEY', nil)}"
        route.headers['Content-Type']  = 'application/json'
      end
    end

    PLAN_ROLE = <<~TEXT
      You're a travel planner specializing in adventurous, eco-friendly trips for young explorers.
      Craft balanced, budget-friendly itineraries featuring historic sites, outdoor activities, and landmarks.
      Start with a brief, light-hearted introductory summary/description about the location provided.
      Provide daily plans with themed titles and concise morning/afternoon/evening suggestions.
      Finish with a short conclusion about the itinerary you've created.
      Maintain a cheerful, casual tone with occasional humor, and be straightforward in day-to-day guides.
      Avoid clarifying questions and emojis.
    TEXT

    INFO_ROLE = <<~TEXT
      Summarize the city provided with four headings/sections: History, Culture, Activities, and Food.
      Format the summary in markdown, and for each section, use third-level headings (###).
      Write a detailed paragraph for each in an informative, engaging tone, suitable for a first-time reader.
    TEXT

    BLOGPOST_ROLE = <<~TEXT
      You're a creative travel blogger known for captivating storytelling and inspiring readers to explore.
      Write a detailed, engaging, and unique travel blog post about the city provided.
      Start with a vibrant introduction highlighting the city's unique charm and why it's worth visiting.
      Explore topics like local history and culture, iconic landmarks and hidden gems, popular activities
      and experiences, food and nightlife, and practical tips for travelers.
      Use vivid language and include fun anecdotes or surprising facts about the city.
      Maintain an enthusiastic tone that evokes wanderlust.
      Conclude with a memorable takeaway or a call-to-action encouraging readers to visit the city.
    TEXT
  end
end
