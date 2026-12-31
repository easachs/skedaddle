# Skedaddle

*Explore more, plan less.*

**Skedaddle** is a **Rails** travel app. Tell it where you're headed and what you're into, and it finds places to go, puts them on a map, and drafts a day-by-day plan you can rearrange, share and take with you.

It started as a Mod 3 group project with separate front and back ends, and grew into one Rails monolith with PostgreSQL, Tailwind and Hotwire.

![Home](docs/home.jpg)

![A trip](docs/trip.jpg)

## What it does
* **Search** any city, park or region by interest, budget and distance. Each kind of place loads on its own, so one slow API never holds up the rest.
* **Plan** by day. Drag stops around, add saved places or anything else you type, and give them times and notes. The AI can draft the days for you, and redrafting never touches what you changed.
* **Places**, a **guide** to the destination with weather, airports and hospitals, and a **packing list** that suggests things based on the trip.
* **Share** a link to a read-only plan. Friends can copy the trip, or join and edit it with you if you let them. Changes show up for everyone as they happen.
* **Calendar export**, a print layout, and a map with pins colored by day.
* **Discover** posts about cities, with comments. Admins manage them at `/admin`.
* **Credits**: each guide or plan the AI writes uses one, and only if it works out. More credits and subscriptions go through Stripe.

## Setup
You need Ruby 3.4.13 and PostgreSQL. Redis is only used in production.

    $ bundle install
    $ bin/rails db:prepare
    $ bin/dev

Then visit localhost:3000. `bin/rails db:seed` adds a demo account with a trip to Denver (see `db/seeds.rb` for how to sign in).

### Environment variables
Put these in `.env`. The app runs without them, but whatever needs a missing key comes back empty.

| Variable | For |
| - | - |
| `GOOGLE_MAPS_KEY` | Geocoding, airports and hospitals, on the server |
| `GOOGLE_MAPS_BROWSER_KEY` | Maps and autocomplete, in the browser. Falls back to `GOOGLE_MAPS_KEY`, but browser keys are public, so use a separate one restricted to your domain |
| `YELP_API_KEY` | Activities and restaurants |
| `RAPID_API_KEY` | Trails, from TrailAPI |
| `WEATHER_API_KEY` | Forecasts, from OpenWeather |
| `OPENAI_KEY` | Guides, plans and Discover posts |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | Signing in with Google |
| `DEVISE_SECRET_KEY`, `DEVISE_PEPPER` | Passwords and sessions |
| `STRIPE_SECRET_KEY`, `STRIPE_CREDITS_ID`, `STRIPE_SUBSCRIPTION_ID` | Checkout, and the two price ids |
| `STRIPE_SIGNING_SECRET` | Checking that webhooks come from Stripe. Without it they are all rejected |
| `SENDGRID_API_KEY`, `MAILER_FROM_ADDRESS` | Email |
| `SENTRY_DSN`, `REDIS_URL` | Error reports and live updates, in production |

## Checks

    $ bundle exec rspec
    $ bundle exec rubocop
    $ bundle exec erb_lint --lint-all
    $ bundle exec brakeman

Specs never call a real API. Responses are recorded in `spec/fixtures/vcr_cassettes` or stubbed.

## How it fits together
* **`TripSearch`** is the search form. It lives in the URL, so searches can be shared and nothing is kept in the session.
* **`Itinerary`** is a trip. It has many **`Place`**s (anything an API found), **`Stop`**s (things planned for a day), **`PackingItem`**s and **`Summary`**s (what the AI wrote), plus **`Membership`**s for friends who can edit.
* **`PlaceFinder`** picks the right service for each kind of place. `BusinessService` (Yelp), `ParkService` (TrailAPI), `PlaceService` (Google) all return unsaved `Place`s.
* **`ApiClient`** is what every service inherits from: timeouts, caching, and `nil` instead of an exception when an API misbehaves.
* **`TripPlanner`** turns an AI draft into stops. **`GptService`** talks to OpenAI.
* **Jobs** do the slow work after a trip is saved. Whenever a trip changes, `broadcasts_refreshes` tells every open page to fetch itself again, and Turbo morphs in the difference.
* A trip is one page. Tabs are links to the same URL with a different `?tab=`, forms redirect back to it, and the map stays put throughout. Sign-in, account and contact open in a dialog from anywhere, and are also normal pages.

## Pitch
  Skedaddle is a travel/exploration app that creates a custom travel itinerary for a given city, address or location. It will be a one stop shop of travel information with ecotourism, historical, outdoors, cultural themes, etc. Businesses could be recommended by various criteria such as budget, distance, rating, etc. Results can return recommendations for parks, hiking, restaurant, museum, etc, as well as cultural information such as literature, music and history.

## End User
  This app is targeted towards people who want to travel but need help deciding where to go and what to do, or anyone interested in learning more about a certain place.

## MVP
  A user will be able to register and login from the homepage. They will have a dashboard with a nav bar ("Skedaddle", “Itineraries”, and “Log Out”). On the dashboard a user can see their saved itineraries with links to their show pages and to delete them. On the search page a user can search by location and receive a generated itinerary with nearby businesses and parks/trails, which is added to that user’s itineraries.

## Stretch (done, apart from the books, movies and music)
  A user can edit an itinerary (selecting what they like, removing unwanted recommendations, adding new restaurants or parks/hikes) and invite other users to view and edit it. They can search for restaurants by budget, distance, and/or rating, or hikes and parks by activities or difficulty. The app could include top books, poetry, movies, music, historical information, and COL/pricing info. There could be more pictures and links on the itinerary.

## Big Stretch (done, apart from voting, hotels and flights)
  Users can share and vote on which itinerary to use. Maps are incorporated. Itineraries have other sections, such as events, museums, and breweries. A user can change the length of their trip (and so the length of their itinerary). Hotel and flight APIs could be incorporated, or links to AirBnB / booking / SkyScanner websites. ChatGPT itinerary generation could be incorporated.
