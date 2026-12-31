# Businesses, parks and places were three tables describing the same thing: somewhere to go on a trip.
class MergeBusinessesAndParksIntoPlaces < ActiveRecord::Migration[7.1]
  def up
    change_table :places, bulk: true do |t|
      t.string :kind
      t.string :categories
      t.string :price
      t.string :phone
      t.string :url
      t.string :thumbnail
      t.text :description
      t.text :directions
      t.decimal :rating, precision: 2, scale: 1
      t.float :lat
      t.float :lon
      t.boolean :favorited, null: false, default: false
    end

    execute <<~SQL
      UPDATE places SET "group" = "group" || 's' WHERE "group" IN ('airport', 'hospital');

      INSERT INTO places (itinerary_id, "group", kind, name, address, categories, price, phone, url, thumbnail,
                          rating, lat, lon, favorited, created_at, updated_at)
      SELECT itinerary_id, "group", kind, name, location, categories, price, phone, url, thumbnail,
             CASE WHEN rating ~ '^[0-9](\\.[0-9]+)?$' THEN rating::decimal END,
             lat, lon, COALESCE(favorited, FALSE), created_at, updated_at
      FROM businesses ORDER BY id;

      INSERT INTO places (itinerary_id, "group", name, address, categories, url, thumbnail, description, directions,
                          lat, lon, created_at, updated_at)
      SELECT itinerary_id, 'parks', name, location, activities, url, thumbnail, description, directions,
             lat, lon, created_at, updated_at
      FROM parks ORDER BY id;
    SQL

    drop_table :businesses
    drop_table :parks
  end

  def down
    create_table :businesses do |t|
      t.string :name, :rating, :price, :categories, :location, :phone, :url, :thumbnail, :kind, :group
      t.references :itinerary, null: false, foreign_key: true
      t.boolean :favorited, default: false
      t.float :lat, :lon
      t.timestamps
    end

    create_table :parks do |t|
      t.string :name, :location, :description, :directions, :activities, :url, :thumbnail
      t.references :itinerary, null: false, foreign_key: true
      t.float :lat, :lon
      t.timestamps
    end

    execute <<~SQL
      INSERT INTO businesses (itinerary_id, "group", kind, name, location, categories, price, phone, url, thumbnail,
                              rating, lat, lon, favorited, created_at, updated_at)
      SELECT itinerary_id, "group", kind, name, address, categories, price, phone, url, thumbnail,
             rating::varchar, lat, lon, favorited, created_at, updated_at
      FROM places WHERE "group" IN ('activities', 'restaurants') ORDER BY id;

      INSERT INTO parks (itinerary_id, name, location, activities, url, thumbnail, description, directions,
                         lat, lon, created_at, updated_at)
      SELECT itinerary_id, name, address, categories, url, thumbnail, description, directions,
             lat, lon, created_at, updated_at
      FROM places WHERE "group" = 'parks' ORDER BY id;

      DELETE FROM places WHERE "group" IN ('activities', 'restaurants', 'parks');
      UPDATE places SET "group" = rtrim("group", 's');
    SQL

    remove_columns :places, :kind, :categories, :price, :phone, :url, :thumbnail, :description, :directions,
                   :rating, :lat, :lon, :favorited
  end
end
