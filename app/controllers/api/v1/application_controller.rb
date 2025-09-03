module Api
  module V1
    class ApplicationController < ActionController::API
      include ActionController::Cookies
      include Authentication
      include Internationalization
      
      before_action :set_locale
      after_action :track_user_activity

      private

      def set_locale
        # Priority order for locale detection:
        # 1. URL parameter (e.g., ?locale=ar)
        # 2. Accept-Language header
        # 3. User preference (if authenticated)
        # 4. Default locale

        locale = params[:locale] || 
                 extract_locale_from_accept_language_header || 
                 (authenticated? && Current.user&.preferred_locale) ||
                 I18n.default_locale

        # Ensure locale is supported
        locale = I18n.default_locale unless I18n.available_locales.include?(locale.to_sym)
        
        I18n.locale = locale
      end

      def extract_locale_from_accept_language_header
        return nil unless request.env['HTTP_ACCEPT_LANGUAGE']
        
        # Parse Accept-Language header
        accepted_languages = request.env['HTTP_ACCEPT_LANGUAGE']
                                   .split(',')
                                   .map { |lang| lang.split(';').first.strip.downcase }

        # Check if any accepted language matches our available locales
        accepted_languages.each do |lang|
          # Check exact match first (e.g., 'ar' or 'en')
          return lang if I18n.available_locales.include?(lang.to_sym)
          
          # Check language prefix (e.g., 'ar-SA' -> 'ar')
          lang_prefix = lang.split('-').first
          return lang_prefix if I18n.available_locales.include?(lang_prefix.to_sym)
        end

        nil
      end

      def track_user_activity
        # Skip tracking for admin routes and health checks
        return if request.path.start_with?('/admin', '/up')
        
        # Skip for certain request methods if needed
        return unless request.get? || request.post? || request.patch? || request.delete?

        if authenticated?
          track_authenticated_user
        else
          track_guest_user
        end
      end

      def track_authenticated_user
        # Update activity for logged-in user
        OnlineUser.update_activity(
          user_id: Current.user.id,
          session_id: session_id_for_request,
          user_agent: request.user_agent,
          path: request.path,
          method: request.method
        )
      end

      def track_guest_user
        # Update activity for guest user (no user_id)
        OnlineUser.update_activity(
          user_id: nil,
          session_id: session_id_for_request,
          user_agent: request.user_agent,
          path: request.path,
          method: request.method
        )
      end

      def session_id_for_request
        # Get session ID from various sources
        request.session_options[:id] || 
        session.id || 
        request.headers['X-Session-ID'] ||
        "guest_#{request.remote_ip}_#{Time.current.to_i}"
      end
    end
  end
end

