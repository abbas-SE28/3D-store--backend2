class Cart < ApplicationRecord
  require 'ulid'
  
  has_many :cart_items, dependent: :destroy
  belongs_to :user, optional: true

  # Attributes
  attribute :status, :string, default: 'active'

  # Validations
  validates :cart_id, presence: true, uniqueness: true
  validates :status, presence: true, inclusion: { in: %w[active converted expired merged] }

  # Scopes
  scope :active, -> { where(status: 'active') }
  scope :expired, -> { where('updated_at < ?', 30.days.ago) }
  scope :by_user, ->(user_id) { where(user_id: user_id) }

  # Callbacks
  before_validation :generate_cart_id, on: :create

  # Class methods
  def self.cleanup_expired_carts
    transaction do
      expired.includes(:cart_items).find_each do |cart|
        cart.release_stock
        cart.update!(status: 'expired')
      end
    end
  end

  # Instance methods
  def active?
    status == 'active'
  end

  def total_amount
    cart_items.sum(&:total_price)
  end

  def merge_with(other_cart)
    return false unless other_cart.is_a?(Cart)

    transaction do
      other_cart.cart_items.each do |item|
        existing_item = cart_items.find_by(
          product_id: item.product_id,
          selected_color: item.selected_color,
          selected_size: item.selected_size,
          selected_material: item.selected_material
        )

        if existing_item
          existing_item.update!(quantity: existing_item.quantity + item.quantity)
        else
          cart_items << item.dup
        end
      end

      other_cart.update!(status: 'merged')
      save!
    end
  end

  def convert_to_order!(order_params)
    transaction do
      order = Order.new(order_params)
      order.user = user if user.present?
      
      cart_items.each do |item|
        order.order_items.build(
          product: item.product,
          quantity: item.quantity,
          selected_color: item.selected_color,
          selected_size: item.selected_size,
          selected_material: item.selected_material
        )
      end

      if order.save
        update!(status: 'converted')
        return order
      else
        raise ActiveRecord::Rollback
        return false
      end
    end
  end

  def release_stock
    cart_items.each(&:release_stock)
  end

  private

  def generate_cart_id
    return if cart_id.present?
    self.cart_id = ULID.generate
  end
end 