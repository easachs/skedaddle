# frozen_string_literal: true

# The next five days, from OpenWeather
class WeatherService < ApiClient
  class << self
    def forecast(location)
      params = { lat: location.lat, lon: location.lon, units: 'imperial' }

      response = cached_json(params) { connection.get('forecast', params) }
      by_day(response).map { |date, readings| summarize(date, readings) }.first(5)
    end

    private

    # OpenWeather sends a reading every three hours, in UTC. Group them by the date at the destination.
    def by_day(response)
      offset = response&.dig(:city, :timezone).to_i
      Array(response&.dig(:list)).group_by { |reading| Time.at(reading[:dt] + offset).utc.to_date }
    end

    def summarize(date, readings)
      temperatures = readings.map { |reading| reading.dig(:main, :temp) }
      conditions = readings.map { |reading| reading.dig(:weather, 0, :main) }

      Forecast.new(date:, high: temperatures.max.round, low: temperatures.min.round,
                   description: conditions.tally.max_by(&:last).first)
    end

    def connection
      connect('https://api.openweathermap.org/data/2.5', params: { appid: ENV.fetch('WEATHER_API_KEY', nil) })
    end
  end
end
