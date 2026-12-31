# frozen_string_literal: true

# Something a traveller can look for, and the Yelp categories behind it.
Interest = Data.define(:name, :group, :categories) do
  def self.all = Interest::ALL
  def self.names = all.map(&:name)
  def self.find(name) = all.find { |interest| interest.name == name }
  def self.in_group(group) = all.select { |interest| interest.group == group }
end

Interest::ALL = {
  'activities' => {
    'Beaches' => 'beaches', 'Comedy' => 'comedyclubs', 'Festivals' => 'festivals,yelpevents',
    'Gardens' => 'gardens', 'Lakes' => 'lakes', 'Landmarks' => 'landmarks',
    'Markets' => 'farmersmarket,fleamarkets', 'Museums' => 'museums',
    'Nightlife' => 'barcrawl,clubcrawl,danceclubs,musicvenues', 'Parks' => 'parks,hiking',
    'Skiing' => 'skiing,skiresorts', 'Spas' => 'spas,saunas,massage,hotsprings',
    'Tours' => 'tours', 'Zoos' => 'zoos,aquariums'
  },
  'restaurants' => {
    'Bakeries' => 'bagels,bakeries,cupcakes,donuts', 'Barbeque' => 'bbq', 'Breweries' => 'breweries',
    'Brunch' => 'breakfast_brunch', 'Cafes' => 'cafes,coffee', 'Caribbean' => 'caribbean',
    'Chinese' => 'chinese,dimsum,wok', 'Italian' => 'italian', 'Indian' => 'indpak',
    'Japanese' => 'japanese,sushi', 'Mexican' => 'mexican', 'Seafood' => 'seafood', 'Steak' => 'steak',
    'Vegetarian' => 'vegan,vegetarian'
  }
}.flat_map { |group, kinds| kinds.map { |name, categories| Interest.new(name:, group:, categories:) } }.freeze
