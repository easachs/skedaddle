class TightenDefaults < ActiveRecord::Migration[7.1]
  def change
    change_column_default :posts, :published, from: nil, to: false
    change_column_null :posts, :published, false, false
    change_column_null :users, :credit, false, 0
    add_index :users, :uid, unique: true
    add_index :users, :subscription_id, unique: true
  end
end
