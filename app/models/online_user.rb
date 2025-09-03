class OnlineUser < ApplicationRecord
  belongs_to :user, optional: true
  
  validates :session_id, presence: true
  validates :last_seen_at, presence: true
  
  # Scopes for different user types and activity status
  scope :active, -> { where('last_seen_at > ?', 5.minutes.ago) }
  scope :registered, -> { where.not(user_id: nil) }
  scope :guests, -> { where(user_id: nil) }
  
  # Class methods for activity tracking
  def self.update_activity(user_id: nil, session_id:, user_agent: nil, path: nil, method: nil)
    return unless session_id.present?
    
    online_user = find_or_initialize_by(user_id: user_id, session_id: session_id)
    online_user.assign_attributes(
      last_seen_at: Time.current,
      user_agent: user_agent,
      path: path,
      method: method
    )
    online_user.save!
    online_user
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to update online activity: #{e.message}"
    nil
  end

  def self.cleanup_old_entries
    where('last_seen_at < ?', 1.hour.ago).delete_all
  end
  
  # Get current activity statistics
  def self.activity_stats
    cleanup_old_entries
    
    active_users = active
    registered_count = active_users.registered.count
    guest_count = active_users.guests.count
    
    {
      registered_users_online: registered_count,
      guests_online: guest_count,
      total_online: registered_count + guest_count,
      timestamp: Time.current
    }
  end
  
  # Check if user is currently online
  def self.user_online?(user_id)
    return false unless user_id
    active.registered.exists?(user_id: user_id)
  end
  
  def active?
    last_seen_at > 5.minutes.ago
  end
  
  def guest?
    user_id.nil?
  end
  
  def registered?
    user_id.present?
  end
end
