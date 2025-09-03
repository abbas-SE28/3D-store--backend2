module Internationalization
  extend ActiveSupport::Concern

  included do
    # Helper method to render localized JSON responses
    def render_localized_json(key_path, status: :ok, **options)
      message = I18n.t(key_path, **options)
      render json: { message: message }, status: status
    end

    # Helper method to render localized error responses
    def render_localized_error(key_path, status: :unprocessable_entity, **options)
      error_message = I18n.t(key_path, **options)
      render json: { error: error_message }, status: status
    end

    # Helper method to render validation errors with localized messages
    def render_validation_errors(model, status: :unprocessable_entity)
      render json: { 
        error: I18n.t('messages.errors.validation_failed'),
        details: model.errors.full_messages 
      }, status: status
    end

    # Helper method to render not found errors
    def render_not_found(resource_name = nil)
      key = resource_name ? "messages.errors.#{resource_name}_not_found" : 'messages.errors.not_found'
      render_localized_error(key, status: :not_found)
    end

    # Helper method to render unauthorized errors
    def render_unauthorized
      render_localized_error('messages.errors.unauthorized', status: :unauthorized)
    end

    # Helper method to render server errors
    def render_server_error(message = nil)
      error_message = message || I18n.t('messages.errors.server_error')
      render json: { error: error_message }, status: :internal_server_error
    end
  end
end
