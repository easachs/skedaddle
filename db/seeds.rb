# frozen_string_literal: true

# A demo account with a planned trip and a few posts, so there is something to look at without calling any APIs.
# Safe to run more than once. Sign in locally as demo@skedaddle.test with the password below.
return unless Rails.env.development?

demo = User.find_or_create_by!(email: 'demo@skedaddle.test') do |user|
  user.username = 'demo'
  user.password = 'explore-more'
end

unless demo.itineraries.exists?(city: 'Denver')
  trip = demo.itineraries.create!(search: 'Denver, CO, USA', city: 'Denver', region: 'Colorado', country: 'United States',
                                  lat: 39.7392, lon: -104.9903, start_date: Date.current + 12, end_date: Date.current + 14)

  places = [
    ['activities', 'Museums', 'Denver Art Museum', '100 W 14th Ave Pkwy, Denver, CO 80204', 39.7371, -104.9893, 4.5],
    ['activities', 'Landmarks', 'Union Station', '1701 Wynkoop St, Denver, CO 80202', 39.7527, -105.0002, 4.4],
    ['activities', 'Gardens', 'Denver Botanic Gardens', '1007 York St, Denver, CO 80206', 39.7320, -104.9613, 4.6],
    ['restaurants', 'Cafes', 'Little Owl Coffee', '1555 Blake St, Denver, CO 80202', 39.7499, -105.0000, 4.5],
    ['restaurants', 'Mexican', 'Los Chingones', '2463 Larimer St, Denver, CO 80205', 39.7571, -104.9861, 3.9],
    ['parks', nil, 'Red Rocks Park', 'Morrison, Colorado', 39.6654, -105.2057, nil],
    ['airports', nil, 'Denver International Airport', '8500 Peña Blvd, Denver, CO 80249', 39.8561, -104.6737, nil]
  ].to_h do |group, kind, name, address, lat, lon, rating|
    [name, trip.places.create!(group:, kind:, name:, address:, lat:, lon:, rating:)]
  end

  [[1, 'Little Owl Coffee', '09:00', nil], [1, 'Union Station', '10:00', 'Wander the great hall.'],
   [1, 'Denver Art Museum', '13:00', 'Book tickets ahead.'], [2, 'Red Rocks Park', '08:00', 'Go early for the stairs.'],
   [2, 'Los Chingones', '18:30', nil]].each do |day, name, starts_at, note|
    trip.stops.create!(day:, place: places[name], starts_at:, note:)
  end
  trip.stops.create!(day: 3, title: 'Pack and head home')
end

return if Post.exists?

{ 'Lisbon' => 'Portugal', 'Kyoto' => 'Japan', 'Reykjavik' => 'Iceland' }.each do |city, country|
  Post.create!(city:, country:, title: "Discover #{city}", published: true,
               content: "<p>#{city} is worth the trip. This is sample text from the seeds.</p>")
end
