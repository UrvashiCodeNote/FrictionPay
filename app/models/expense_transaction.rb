class ExpenseTransaction < ApplicationRecord
  UPI_APPS = %w[GPay PhonePe Paytm].freeze

  belongs_to :user

  validates :amount, numericality: { greater_than: 0, less_than_or_equal_to: 1_000_000 }
  validates :merchant, presence: true, length: { maximum: 80 }
  validates :source_app, inclusion: { in: UPI_APPS }
  validates :occurred_at, presence: true
  validate :prevent_accidental_duplicate, on: :create
  validate :merchant_contact_or_upi_format

  before_validation :set_occurred_at
  before_validation :set_source_app
  before_validation :normalize_merchant

  private

  def set_occurred_at
    self.occurred_at ||= Time.current
  end

  def set_source_app
    self.source_app = source_app.presence || "GPay"
  end

  def normalize_merchant
    self.merchant = merchant.to_s.strip
  end

  def merchant_contact_or_upi_format
    return if merchant.blank?

    upi_regex = /\A[a-zA-Z0-9.\-_]{2,}@[a-zA-Z]{2,}\z/
    contact_regex = /\A[a-zA-Z0-9 .,'&()\-]{3,80}\z/
    return if merchant.match?(upi_regex) || merchant.match?(contact_regex)

    errors.add(:merchant, "must be a valid UPI ID or contact name")
  end

  def prevent_accidental_duplicate
    return if user.blank? || amount.blank? || merchant.blank?

    duplicate = user.expense_transactions
      .where("lower(merchant) = ?", merchant.downcase)
      .where(amount: amount)
      .where(source_app: source_app)
      .where("created_at >= ?", 20.seconds.ago)
      .exists?

    errors.add(:base, "Duplicate payment detected. Please wait and verify recent activity.") if duplicate
  end
end
