# frozen_string_literal: true

class GptService < ApiClient
  MODEL = 'gpt-6-luna'

  PLAN_ROLE = <<~TEXT
    You're a travel planner specializing in adventurous, eco-friendly trips for young explorers.
    Craft balanced, budget-friendly days featuring historic sites, outdoor activities, landmarks and good food.
    Return exactly as many days as you are asked for, with three to five stops in each, ordered by time of day.
    Prefer the traveller's saved places, favorites first, and group stops that are near each other.
    For a saved place, set place_id to its id. For anything else worth seeing, set place_id to null.
    Use each place once. Give times as 24-hour HH:MM. Keep each note to one practical, cheerful sentence.
    In the overview, introduce the trip in two or three light-hearted sentences. Avoid questions and emojis.
  TEXT

  INFO_ROLE = <<~TEXT
    Summarize the place provided with four headings/sections: History, Culture, Activities, and Food.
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

  object = lambda do |properties|
    { type: 'object', additionalProperties: false, required: properties.keys, properties: }
  end
  text = { type: 'string' }
  stop = object.call(place_id: { type: %w[integer null] }, title: text, time: text, note: text)
  day = object.call(stops: { type: 'array', items: stop })
  plan = object.call(overview: text, days: { type: 'array', items: day })
  PLAN_FORMAT = { type: 'json_schema', json_schema: { name: 'trip_plan', strict: true, schema: plan } }.freeze

  class << self
    def info(destination) = to_html(complete(INFO_ROLE, destination))
    def blogpost(city) = to_html(complete(BLOGPOST_ROLE, city))

    # Returns { overview: html, days: [{ stops: [{ place_id:, title:, time:, note: }] }] }
    def plan(prompt)
      answer = complete(PLAN_ROLE, prompt, response_format: PLAN_FORMAT)
      plan = JSON.parse(answer, symbolize_names: true) if answer
      plan&.merge(overview: to_html(plan[:overview]))
    rescue JSON::ParserError
      nil
    end

    private

    def complete(role, input, **options)
      return if input.blank?

      choice = json { connection.post('v1/chat/completions', request(role, input).merge(options)) }&.dig(:choices, 0)
      return choice.dig(:message, :content).presence if choice&.dig(:finish_reason) == 'stop'

      Rails.logger.warn('GptService returned no usable output')
      nil
    end

    def request(role, input)
      { model: MODEL, reasoning_effort: 'none', max_completion_tokens: 6_000,
        messages: [{ role: 'system', content: role }, { role: 'user', content: input }] }
    end

    def to_html(markdown)
      return if markdown.blank?

      renderer = Redcarpet::Render::HTML.new(filter_html: true, hard_wrap: true, safe_links_only: true)
      Redcarpet::Markdown.new(renderer).render(markdown)
    end

    def connection
      connect('https://api.openai.com', timeout: 60,
                                        headers: { 'Authorization' => "Bearer #{ENV.fetch('OPENAI_KEY', nil)}" })
    end
  end
end
