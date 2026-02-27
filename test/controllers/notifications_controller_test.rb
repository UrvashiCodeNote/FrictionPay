require "test_helper"

class NotificationsControllerTest < ActionDispatch::IntegrationTest
  test "redirects to login when not authenticated" do
    get notifications_path
    assert_redirected_to login_path
  end
end
