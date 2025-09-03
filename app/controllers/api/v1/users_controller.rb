module Api
  module V1
class UsersController < ApplicationController
  allow_unauthenticated_access only: [:create]
  before_action :require_admin, only: [:index]
  before_action :require_authentication, only: [:show, :update]
  
  def index
    users = User.all
    render json: users
  end

  def show
    render json: { 
      user: {
        id: Current.user.id,
        email_address: Current.user.email_address,
        first_name: Current.user.first_name,
        last_name: Current.user.last_name,
        role: Current.user.role,
        preferred_locale: Current.user.preferred_locale,
        created_at: Current.user.created_at
      }
    }
  end

  def update
    if Current.user.update(update_user_params)
      # Update locale if changed
      I18n.locale = Current.user.preferred_locale if params[:user][:preferred_locale]
      
      render json: { 
        message: I18n.t('messages.success.updated'),
        user: {
          id: Current.user.id,
          email_address: Current.user.email_address,
          first_name: Current.user.first_name,
          last_name: Current.user.last_name,
          role: Current.user.role,
          preferred_locale: Current.user.preferred_locale,
          created_at: Current.user.created_at
        }
      }
    else
      render_validation_errors(Current.user)
    end
  end

  def create
    user = User.new(user_params)
    if user.save
      # Set the locale for the response based on user's preference
      I18n.locale = user.preferred_locale if user.preferred_locale
      
      start_new_session_for user
      render json: { 
        message: I18n.t('messages.success.registered'), 
        user: { 
          id: user.id, 
          email_address: user.email_address,
          first_name: user.first_name,
          last_name: user.last_name,
          preferred_locale: user.preferred_locale
        } 
      }, status: :created
    else
      render_validation_errors(user)
    end
  end

  private
  
  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation, :first_name, :last_name, :role, :preferred_locale)
  end

  def update_user_params
    params.require(:user).permit(:first_name, :last_name, :preferred_locale, :password, :password_confirmation)
  end

  def require_admin
    unless Current.user&.admin?
      render_unauthorized
    end
  end
end
end
end 