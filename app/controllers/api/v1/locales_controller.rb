module Api
  module V1
    class LocalesController < ApplicationController
      # Skip automatic locale setting for these methods to avoid conflicts
      skip_before_action :set_locale, only: [:index, :set_locale]
      before_action :require_authentication, only: [:update_user_preference]

      # GET /api/v1/locales
      def index
        render json: {
          available_locales: I18n.available_locales,
          current_locale: I18n.locale,
          default_locale: I18n.default_locale
        }
      end

      # POST /api/v1/locales/set
      def set_locale
        locale = params[:locale]&.to_s&.to_sym
        
        if I18n.available_locales.include?(locale)
          I18n.locale = locale
          render json: { 
            message: I18n.t('messages.success.updated'),
            current_locale: I18n.locale 
          }
        else
          render json: { 
            error: "Invalid locale '#{locale}'. Available locales are: #{I18n.available_locales.join(', ')}",
            available_locales: I18n.available_locales 
          }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/locales/user_preference
      def update_user_preference
        locale = params[:locale]&.to_s
        
        if Current.user.update(preferred_locale: locale)
          I18n.locale = locale
          render json: { 
            message: I18n.t('messages.success.updated'),
            user: Current.user.as_json.merge(preferred_locale: locale)
          }
        else
          render json: { 
            errors: Current.user.errors.full_messages 
          }, status: :unprocessable_entity
        end
      end

      private

      def locale_params
        params.permit(:locale)
      end
    end
  end
end
