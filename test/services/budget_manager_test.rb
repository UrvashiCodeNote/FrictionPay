require "test_helper"

class BudgetManagerTest < ActiveSupport::TestCase
  test "creates milestone reminder with balance left for each 500 spend bucket" do
    user = users(:one)
    user.notifications.delete_all
    budget = user.budget
    budget.update!(total_limit: 5000, current_spent: 0, interval_step: 500, cycle_start_date: Date.current.beginning_of_month)

    manager = BudgetManager.new(user)
    manager.add_transaction!(amount: 500, merchant: "chai@upi", source_app: "GPay")

    milestone = user.notifications.find_by(notification_type: "milestone", threshold_bucket: 1)
    assert milestone.present?
    assert_equal "Reminder: you spent 500. Balance left 4500.", milestone.message
  end

  test "returns cycle days remaining for monthly cycle" do
    user = users(:one)
    budget = user.budget
    budget.update!(total_limit: 5000, current_spent: 500, interval_step: 500, cycle_start_date: Date.new(2026, 2, 1))

    travel_to Time.zone.local(2026, 2, 27, 10, 0, 0) do
      summary = BudgetManager.new(user).burn_rate_summary
      assert_equal 1, summary[:cycle_days_remaining]
      assert_equal BigDecimal("4500"), summary[:remaining]
    end
  end
end
