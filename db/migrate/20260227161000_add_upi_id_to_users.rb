class AddUpiIdToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :upi_id, :string
    add_index :users, :upi_id, unique: true
  end
end
