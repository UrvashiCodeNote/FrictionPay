class Notification < ApplicationRecord
  belongs_to :user

  TYPES = %w[milestone overspending near_limit impulse recurring_subscription].freeze

  validates :message, presence: true
  validates :notification_type, inclusion: { in: TYPES }
end
