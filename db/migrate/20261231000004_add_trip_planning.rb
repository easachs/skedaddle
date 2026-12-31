class AddTripPlanning < ActiveRecord::Migration[7.1]
  def change
    create_table :stops do |t|
      t.references :itinerary, null: false, foreign_key: true
      t.references :place, foreign_key: true
      t.integer :day, null: false
      t.integer :position, null: false, default: 0
      t.string :title
      t.time :starts_at
      t.text :note
      t.boolean :generated, null: false, default: false
      t.timestamps
      t.index %i[itinerary_id day position]
    end

    create_table :packing_items do |t|
      t.references :itinerary, null: false, foreign_key: true
      t.string :content, null: false
      t.boolean :packed, null: false, default: false
      t.timestamps
    end

    create_table :memberships do |t|
      t.references :itinerary, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.timestamps
      t.index %i[itinerary_id user_id], unique: true
    end

    change_table :itineraries, bulk: true do |t|
      t.integer :pending_searches, null: false, default: 0
      t.string :share_token
      t.boolean :open_to_editors, null: false, default: false
    end
    add_index :itineraries, :share_token, unique: true

    # Existing summaries were all written successfully, so they start out as ready (0).
    add_column :summaries, :status, :integer, null: false, default: 0
    add_index :summaries, %i[itinerary_id kind], unique: true
    remove_index :summaries, :itinerary_id
  end
end
