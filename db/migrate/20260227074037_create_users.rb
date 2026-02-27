class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.decimal :monthly_income, precision: 12, scale: 2, null: false, default: 0
      t.decimal :spending_limit, precision: 12, scale: 2, null: false, default: 0

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
