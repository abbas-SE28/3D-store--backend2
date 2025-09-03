module Api
  module V1
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create destroy ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { render json: { error: "Too many attempts. Try again later." }, status: :too_many_requests }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      token = start_new_session_for(user)
      render json: { 
        message: "Signed in successfully", 
        token: token,
        user: { 
          id: user.id, 
          email_address: user.email_address 
        } 
      }, status: :ok
    else
      render json: { error: "Invalid email address or password" }, status: :unauthorized
    end
  end

  def destroy
    terminate_session
    render json: { message: "Signed out successfully" }, status: :ok
  end
end
end
end