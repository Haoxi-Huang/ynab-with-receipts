class ApplicationController < ActionController::Base
  before_action :require_login
  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  # Service for the plan picked in the request, or the default plan if none was.
  def ynab_for_requested_plan
    budget_id = params[:budget_id].presence
    if budget_id && AppConfig.ynab_budget_ids.exclude?(budget_id)
      raise YnabService::ApiError, "Unknown YNAB plan"
    end

    YnabService.new(budget_id: budget_id)
  end

  def require_login
    unless logged_in?
      session[:return_to] = request.fullpath
      redirect_to login_path, alert: "Please sign in to continue."
    end
  end
end
