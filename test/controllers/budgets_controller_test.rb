require "test_helper"

class BudgetsControllerTest < ActionDispatch::IntegrationTest
  test "redirects to login when not authenticated" do
    patch budget_path, params: {
      budget: { total_limit: 20_000 }
    }

    assert_redirected_to login_path
  end
end
