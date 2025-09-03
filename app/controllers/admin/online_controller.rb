
    # Legacy Redis implementation (commented out for reference)
# module Admin
#   class OnlineController < BaseController
#     ONLINE_USER_KEY = 'online:users:*'
#     ONLINE_GUEST_KEY = 'online:guests:*'
# 
#     def index
#       redis = Rails.cache.redis
#       user_ids = redis.keys(ONLINE_USER_KEY).map { |k| k.split(':').last.to_i }
#       guest_cnt = redis.keys(ONLINE_GUEST_KEY).size
# 
#       render json: {
#         active_user_ids: user_ids,
#         guest_online_count: guest_cnt
#       }
#     end
#   end
# end

module Admin
  class OnlineController < ApplicationController
    include Authentication
    before_action :authenticate_token
    before_action :require_admin
    
    def index
      # Get current online activity statistics
      stats = OnlineUser.activity_stats
      
      render json: stats
    end
    
    def show
      # Optional: Get detailed information about online users
      OnlineUser.cleanup_old_entries
      
      active_users = OnlineUser.active.includes(:user)
      
      registered_users = active_users.registered.map do |ou|
        {
          user_id: ou.user_id,
          email: ou.user&.email_address,
          last_seen_at: ou.last_seen_at,
          session_id: ou.session_id[0..8] + '...' # Truncated for privacy
        }
      end
      
      render json: {
        registered_users: registered_users,
        guest_count: active_users.guests.count,
        total_active: active_users.count,
        timestamp: Time.current
      }
    end
    
    def cleanup
      # Manual cleanup endpoint for testing/maintenance
      deleted_count = OnlineUser.cleanup_old_entries
      
      render json: {
        message: "Cleaned up #{deleted_count} old entries",
        remaining_active: OnlineUser.active.count
      }
    end
  end
end