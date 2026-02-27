require "test_helper"

class ExpenseTransactionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Expense Test User",
      email: "expense-test@example.com",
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
  end

  test "redirects to login when not authenticated" do
    post expense_transactions_path, params: {
      expense_transaction: {
        merchant: "test@upi",
        amount: 100,
        occurred_at: Time.current
      }
    }

    assert_redirected_to login_path
  end

  test "requires linked upi id for manual expense tracking" do
    post login_path, params: { session: { email: @user.email, password: "password123" } }

    post expense_transactions_path, params: {
      expense_transaction: {
        merchant: "shop@upi",
        amount: 100,
        source_app: "GPay"
      }
    }

    assert_redirected_to root_path
    assert_match "Link your UPI ID", flash[:alert]
  end

  test "creates transaction after upi is linked" do
    @user.update!(upi_id: "me@okhdfcbank")
    post login_path, params: { session: { email: @user.email, password: "password123" } }

    assert_difference("ExpenseTransaction.count", 1) do
      post expense_transactions_path, params: {
        expense_transaction: {
          merchant: "tea@okaxis",
          amount: 500,
          source_app: "GPay"
        }
      }
    end

    assert_redirected_to root_path
    assert_equal 500, @user.reload.budget.current_spent.to_i
  end

  test "syncs transaction from upi sms text" do
    @user.update!(upi_id: "me@okhdfcbank")
    post login_path, params: { session: { email: @user.email, password: "password123" } }

    assert_difference("ExpenseTransaction.count", 1) do
      post sync_upi_expense_transactions_path, params: {
        upi_message: "Rs 500 paid to tea@okaxis via GPay Ref 12345"
      }
    end

    tx = ExpenseTransaction.order(:id).last
    assert_equal "tea@okaxis", tx.merchant
    assert_equal "GPay", tx.source_app
    assert_equal 500, tx.amount.to_i
  end

  test "shows overspending alert on first submit without confirmation" do
    @user.update!(upi_id: "me@okhdfcbank")
    @user.budget.update!(total_limit: 1000, current_spent: 900)
    post login_path, params: { session: { email: @user.email, password: "password123" } }

    assert_no_difference("ExpenseTransaction.count") do
      post expense_transactions_path, params: {
        expense_transaction: {
          merchant: "tea@okaxis",
          amount: 200,
          source_app: "GPay"
        }
      }
    end

    assert_redirected_to root_path
    assert_match "Overspending alert", flash[:alert]
  end
end
