class AddUniqueIndexToPayments < ActiveRecord::Migration[7.1]
  def change
    add_index :payments, :payment_id, unique: true
  end
end
