class AddAuthFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :name, :string, null: false, default: ""
    add_column :users, :role, :string, null: false, default: "user"
    add_column :users, :password_salt, :string, null: false, default: ""
    add_column :users, :password_hash, :string, null: false, default: ""
    add_column :users, :reset_password_token_digest, :string
    add_column :users, :reset_password_sent_at, :datetime
    add_index :users, :role
    add_index :users, :reset_password_token_digest
  end
end
