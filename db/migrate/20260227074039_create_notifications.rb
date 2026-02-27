class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :message, null: false
      t.integer :threshold_bucket
      t.string :notification_type, null: false
      t.boolean :read, null: false, default: false

      t.timestamps
    end
    add_index :notifications, [ :user_id, :notification_type, :threshold_bucket ], unique: true, name: "idx_notifications_uniqueness"
  end
end
