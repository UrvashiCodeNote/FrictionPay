require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "accepts valid upi id" do
    user = User.new(
      name: "UPI Valid User",
      email: "upi-valid@example.com",
      monthly_income: 20000,
      spending_limit: 5000,
      password: "password123",
      password_confirmation: "password123",
      role: "user",
      upi_id: "rahul123@oksbi"
    )

    assert user.valid?
  end

  test "rejects invalid upi id" do
    user = User.new(
      name: "UPI Invalid User",
      email: "upi-invalid@example.com",
      monthly_income: 20000,
      spending_limit: 5000,
      password: "password123",
      password_confirmation: "password123",
      role: "user",
      upi_id: "not-a-valid-upi"
    )

    assert_not user.valid?
    assert_includes user.errors[:upi_id], "must be a valid UPI ID (e.g. name@bank)"
  end
end
