class CleanupOnlineUsersJob < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "Starting cleanup of old online user entries"
    
    # Clean up entries older than the configured timeout (default 5 minutes)
    deleted_count = OnlineUser.cleanup_old_entries
    
    Rails.logger.info "Cleaned up #{deleted_count} old online user entries"
    
    # Log current stats for monitoring
    stats = OnlineUser.activity_stats
    Rails.logger.info "Current online activity: #{stats[:total_online]} users (#{stats[:authenticated_online]} authenticated, #{stats[:guest_online]} guests)"
  end
end
