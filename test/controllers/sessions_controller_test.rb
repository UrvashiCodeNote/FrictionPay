require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Session Test User",
      email: "session-test@example.com",
      monthly_income: 25000,
      spending_limit: 5000,
      password: "password123",
      password_confirmation: "password123",
      role: "user"
    )
  end

  test "login with valid credentials sets session and redirects to dashboard" do
    post login_path, params: { session: { email: @user.email, password: "password123" } }

    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
    assert_match "FrictionPay", @response.body
  end

  test "login with invalid credentials returns unprocessable entity" do
    post login_path, params: { session: { email: @user.email, password: "wrong-pass" } }

    assert_response :unprocessable_entity
    assert_match "Invalid email or password", @response.body
  end

  test "logout clears session and redirects to login" do
    post login_path, params: { session: { email: @user.email, password: "password123" } }
    delete logout_path

    assert_redirected_to login_path
    follow_redirect!
    assert_response :success
  end

  test "legacy users sign out path logs out user" do
    post login_path, params: { session: { email: @user.email, password: "password123" } }
    get "/users/sign_out"

    assert_redirected_to login_path
    follow_redirect!
    assert_response :success
  end
end
