class Budget < ApplicationRecord
  belongs_to :user

  validates :total_limit, numericality: { greater_than: 0 }
  validates :current_spent, numericality: { greater_than_or_equal_to: 0 }
  validates :interval_step, numericality: { greater_than: 0 }
  validates :cycle_start_date, presence: true
end
