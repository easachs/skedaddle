# frozen_string_literal: true

# Shared stand-ins for the outside world
module ApiStubs
  def denver
    Destination.new(search: 'Denver, CO, USA', city: 'Denver', region: 'Colorado', country: 'United States',
                    lat: 39.7392358, lon: -104.990251, span: 55)
  end

  def stub_geocode(destination = denver)
    allow(GeocodeService).to receive(:geocode).and_return(destination)
  end

  def openai_url = 'https://api.openai.com/v1/chat/completions'

  def stub_openai(content, finish_reason: 'stop')
    stub_request(:post, openai_url)
      .to_return(status: 200, body: { choices: [{ finish_reason:, message: { content: } }] }.to_json)
  end
end
