class CreateExpenseTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :expense_transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :merchant
      t.datetime :occurred_at, null: false

      t.timestamps
    end

    add_index :expense_transactions, [ :user_id, :created_at ]
  end
end
