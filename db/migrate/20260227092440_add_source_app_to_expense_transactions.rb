class AddSourceAppToExpenseTransactions < ActiveRecord::Migration[8.0]
  def change
    add_column :expense_transactions, :source_app, :string, null: false, default: "GPay"
    add_index :expense_transactions, :source_app
  end
end
