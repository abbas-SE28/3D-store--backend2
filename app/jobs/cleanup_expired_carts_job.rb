class CleanupExpiredCartsJob < ApplicationJob
  queue_as :default

  def perform
    Rails.logger.info "Starting cleanup of expired carts"
    count = 0

    Cart.transaction do
      Cart.expired.find_each do |cart|
        cart.release_stock
        cart.update!(status: 'expired')
        count += 1
      end
    end

    Rails.logger.info "Completed cleanup of #{count} expired carts"
  end
end 