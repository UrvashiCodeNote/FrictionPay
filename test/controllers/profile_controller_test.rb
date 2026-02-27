require "test_helper"

class ProfileControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Profile Test User",
      email: "profile-test@example.com",
      monthly_income: 30000,
      spending_limit: 5000,
      password: "password123",
      password_confirmation: "password123",
      role: "user"
    )
    @user.create_budget!(
      total_limit: 5000,
      current_spent: 0,
      interval_step: 500,
      cycle_start_date: Date.current.beginning_of_month
    )
    post login_path, params: { session: { email: @user.email, password: "password123" } }
  end

  test "updates linked upi id" do
    patch profile_path, params: {
      user: {
        name: @user.name,
        email: @user.email,
        monthly_income: @user.monthly_income,
        spending_limit: @user.spending_limit,
        upi_id: "me@okhdfcbank"
      }
    }

    assert_redirected_to profile_path
    assert_equal "me@okhdfcbank", @user.reload.upi_id
  end

  test "rejects invalid upi id on profile update" do
    patch profile_path, params: {
      user: {
        name: @user.name,
        email: @user.email,
        monthly_income: @user.monthly_income,
        spending_limit: @user.spending_limit,
        upi_id: "invalid-upi"
      }
    }

    assert_response :unprocessable_entity
    assert_nil @user.reload.upi_id
  end

  test "deletes account via profile destroy" do
    assert_difference("User.count", -1) do
      delete profile_path
    end

    assert_redirected_to login_path
  end
end
