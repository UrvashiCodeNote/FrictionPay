class CreateBudgets < ActiveRecord::Migration[8.0]
  def change
    create_table :budgets do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :total_limit, precision: 12, scale: 2, null: false, default: 0
      t.decimal :current_spent, precision: 12, scale: 2, null: false, default: 0
      t.decimal :interval_step, precision: 12, scale: 2, null: false, default: 500
      t.date :cycle_start_date, null: false
      t.boolean :overspend_alert_sent, null: false, default: false

      t.timestamps
    end
  end
end
