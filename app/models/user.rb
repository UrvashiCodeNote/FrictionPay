class User < ApplicationRecord
  require "openssl"
  require "base64"

  PASSWORD_ITERATIONS = 20_000
  PASSWORD_KEY_LENGTH = 32

  has_one :budget, dependent: :destroy
  has_many :expense_transactions, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_one_attached :avatar

  attr_accessor :password, :password_confirmation

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :role, inclusion: { in: %w[user admin] }
  validates :monthly_income, numericality: { greater_than: 0 }
  validates :spending_limit, numericality: { greater_than: 0 }
  validates :upi_id, uniqueness: { case_sensitive: false }, allow_blank: true
  validates :upi_id,
            format: { with: /\A[a-zA-Z0-9.\-_]{2,}@[a-zA-Z]{2,}\z/, message: "must be a valid UPI ID (e.g. name@bank)" },
            allow_blank: true
  validates :password, length: { minimum: 8 }, if: :password_required?
  validates :password, confirmation: true, if: :password_required?
  validate :spending_limit_within_income
  validate :avatar_constraints

  before_validation :normalize_email
  before_validation :normalize_upi_id
  before_save :apply_password_hash, if: :password_required?

  def remaining_budget
    budget.total_limit - budget.current_spent
  end

  def initials
    name.to_s.strip.split.map { |part| part[0] }.join.first(2).upcase.presence || "U"
  end

  def admin?
    role == "admin"
  end

  def authenticate(candidate_password)
    return false if password_salt.blank? || password_hash.blank?

    ActiveSupport::SecurityUtils.secure_compare(password_hash, self.class.hash_password(candidate_password, password_salt))
  end

  def generate_password_reset_token!
    raw_token = SecureRandom.urlsafe_base64(32)
    digest = self.class.hash_token(raw_token)
    update!(
      reset_password_token_digest: digest,
      reset_password_sent_at: Time.current
    )
    raw_token
  end

  def reset_password!(token:, new_password:, new_password_confirmation:)
    return false if reset_password_sent_at.blank? || reset_password_sent_at < 30.minutes.ago
    return false unless ActiveSupport::SecurityUtils.secure_compare(reset_password_token_digest.to_s, self.class.hash_token(token))

    self.password = new_password
    self.password_confirmation = new_password_confirmation
    self.reset_password_token_digest = nil
    self.reset_password_sent_at = nil
    save
  end

  def self.hash_token(token)
    OpenSSL::Digest::SHA256.hexdigest(token.to_s)
  end

  def self.hash_password(password, salt)
    key = OpenSSL::PKCS5.pbkdf2_hmac(
      password.to_s,
      salt.to_s,
      PASSWORD_ITERATIONS,
      PASSWORD_KEY_LENGTH,
      "sha256"
    )
    Base64.strict_encode64(key)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def normalize_upi_id
    self.upi_id = upi_id.to_s.strip.downcase.presence
  end

  def password_required?
    password.present? || password_hash.blank?
  end

  def apply_password_hash
    self.password_salt = SecureRandom.hex(16)
    self.password_hash = self.class.hash_password(password, password_salt)
  end

  def spending_limit_within_income
    return if spending_limit.blank? || monthly_income.blank?
    return if spending_limit <= monthly_income

    errors.add(:spending_limit, "must be less than or equal to monthly income")
  end

  def avatar_constraints
    return unless avatar.attached?

    allowed = %w[image/png image/jpeg image/jpg image/webp]
    unless allowed.include?(avatar.content_type)
      errors.add(:avatar, "must be PNG, JPG, or WEBP")
    end

    if avatar.blob.byte_size > 5.megabytes
      errors.add(:avatar, "must be under 5MB")
    end
  end
end
