class NotificationsController < ApplicationController
  def index
    @notifications, @pagination = paginate(
      current_user.notifications.order(created_at: :desc),
      per_page: 8
    )
  end
end
