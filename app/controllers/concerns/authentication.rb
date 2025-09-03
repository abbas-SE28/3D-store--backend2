module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_token
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :authenticate_token, **options
    end
  end

  private
    def authenticated?
      Current.user.present?
    end

    def require_authentication
      authenticate_token || request_authentication
    end

    def authenticate_token
      return unless token = extract_token_from_header
      
      if payload = decode_jwt_token(token)
        Current.user = User.find_by(id: payload['user_id'])
      end
    end

    def extract_token_from_header
      auth_header = request.headers['Authorization']
      return nil unless auth_header
      auth_header.split(' ').last
    end

    def request_authentication
      render json: { error: "Authentication required" }, status: :unauthorized
    end

    def generate_token_for(user)
      token = encode_jwt_token({ user_id: user.id })
      Current.user = user
      token
    end

    def start_new_session_for(user)
      generate_token_for(user)
    end

    def terminate_session
      Current.user = nil
    end

    def encode_jwt_token(payload)
      JWT.encode(payload, jwt_secret_key)
    end

    def decode_jwt_token(token)
      JWT.decode(token, jwt_secret_key).first
    rescue JWT::DecodeError
      nil
    end

    def jwt_secret_key
      Rails.application.credentials.secret_key_base
    end

    def require_admin
      unless authenticated? && Current.user.admin?
        render json: { error: "Admin access required" }, status: :forbidden
      end
    end
end
