module RateLimiter
  extend ActiveSupport::Concern

  included do
    class_attribute :rate_limit_threshold, :rate_limit_interval
    before_action :check_rate_limit
  end

  class_methods do
    def rate_limit(threshold:, interval:)
      self.rate_limit_threshold = threshold
      self.rate_limit_interval = interval
    end
  end

  private

  def check_rate_limit
    return unless rate_limit_threshold && rate_limit_interval

    key = "rate_limit:#{rate_limit_key}:#{Time.current.to_i / rate_limit_interval.to_i}"
    count = Rails.cache.increment(key, 1, expires_in: rate_limit_interval)
    
    # Handle case where increment returns nil (cache doesn't support increment)
    if count.nil?
      current_count = Rails.cache.read(key) || 0
      count = current_count + 1
      Rails.cache.write(key, count, expires_in: rate_limit_interval)
    end

    if count.to_i > rate_limit_threshold
      render json: { 
        error: "Rate limit exceeded. Please try again in #{time_until_reset} seconds." 
      }, status: :too_many_requests
    end
  end

  def rate_limit_key
    if authenticated?
      "user:#{Current.user.id}"
    else
      "ip:#{request.remote_ip}"
    end
  end

  def time_until_reset
    interval = rate_limit_interval.to_i
    current_window = Time.current.to_i / interval * interval
    (current_window + interval) - Time.current.to_i
  end
end 