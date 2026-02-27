class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :signed_in?

  before_action :require_login

  private

  def current_user
    return @current_user if defined?(@current_user)
    return @current_user = nil if session[:user_id].blank?

    @current_user = User.find_by(id: session[:user_id])
  end

  def signed_in?
    current_user.present?
  end

  def require_login
    return if signed_in?

    redirect_to login_path, alert: "Please login to continue."
  end

  def require_admin!
    return if current_user&.admin?

    redirect_to root_path, alert: "Admin access required."
  end

  def budget_manager
    @budget_manager ||= BudgetManager.new(current_user).tap(&:ensure_budget!)
  end

  def paginate(scope, per_page: 12)
    page = params[:page].to_i
    page = 1 if page < 1

    total_count = scope.count
    total_pages = (total_count.to_f / per_page).ceil
    total_pages = 1 if total_pages.zero?
    page = total_pages if page > total_pages

    records = scope.offset((page - 1) * per_page).limit(per_page)
    pagination = {
      page: page,
      per_page: per_page,
      total_count: total_count,
      total_pages: total_pages
    }
    [ records, pagination ]
  end
end
