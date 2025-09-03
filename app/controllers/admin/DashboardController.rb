class Admin::DashboardController < ApplicationController
  include Authentication
  before_action :require_admin

  def index
    @users = User.all
    render json: @users
  end

  def show
    @user = User.find(params[:id])
    render json: @user
  end

  private
  
  def require_admin
    unless Current.user&.admin?
      render json: { error: "Unauthorized. Admin access required." }, status: :forbidden
    end
  end
end