class Order < ApplicationRecord
  belongs_to :user, optional: true
  has_many :order_items, dependent: :destroy

  accepts_nested_attributes_for :order_items

  # Validations
  validates :order_number, presence: true, uniqueness: true
  validates :customer_name, presence: true
  validates :customer_phone, presence: true, format: { with: /\A\+[1-9]\d{1,14}\z/, message: "must be in E.164 format" }
  validates :delivery_address, presence: true
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, presence: true, inclusion: { in: %w[pending confirmed fulfilled cancelled] }
  validates :fulfillment_status, presence: true, inclusion: { in: %w[unfulfilled fulfilled] }
  validates :payment_method, presence: true

  # Scopes
  scope :pending, -> { where(status: 'pending') }
  scope :confirmed, -> { where(status: 'confirmed') }
  scope :fulfilled, -> { where(status: 'fulfilled') }
  scope :cancelled, -> { where(status: 'cancelled') }
  scope :unfulfilled, -> { where(fulfillment_status: 'unfulfilled') }
  scope :by_customer_phone, ->(phone) { where(customer_phone: phone) }

  # Callbacks
  before_validation :generate_order_number, on: :create
  before_validation :calculate_total_amount

  # State machine methods
  def confirm!
    return false unless can_confirm?
    update!(status: 'confirmed')
  end

  def fulfill!
    return false unless can_fulfill?
    update!(status: 'fulfilled', fulfillment_status: 'fulfilled')
  end

  def cancel!
    return false unless can_cancel?
    
    transaction do
      release_stock
      update!(status: 'cancelled')
    end
  end

  def unfulfill!
    return false unless can_unfulfill?
    update!(fulfillment_status: 'unfulfilled')
  end

  private

  def generate_order_number
    return if order_number.present?
    
    date = Time.current.strftime('%Y-%m-%d')
    
    # Use a loop to handle race conditions
    loop do
      # Get the highest sequence number for today
      last_order = Order.where("order_number LIKE ?", "OR-#{date}-%")
                       .order(:order_number)
                       .last
      
      sequence = if last_order
                   # Extract sequence from last order number
                   last_order.order_number.split('-').last.to_i + 1
                 else
                   1
                 end
      
      candidate_number = sprintf("OR-%s-%05d", date, sequence)
      
      # Check if this number is already taken
      unless Order.exists?(order_number: candidate_number)
        self.order_number = candidate_number
        break
      end
    end
  end

  def calculate_total_amount
    # Calculate total from order items, including new (unsaved) ones
    total = order_items.sum do |item|
      if item.unit_price.present? && item.quantity.present?
        item.unit_price * item.quantity
      else
        0
      end
    end
    
    self.total_amount = total
  end

  def can_confirm?
    status == 'pending'
  end

  def can_fulfill?
    status == 'confirmed' && fulfillment_status == 'unfulfilled'
  end

  def can_cancel?
    %w[pending confirmed].include?(status)
  end

  def can_unfulfill?
    status == 'fulfilled' && fulfillment_status == 'fulfilled'
  end

  def release_stock
    order_items.each do |item|
      next unless item.product
      
      # Find the specific stock for this variant
      stock = item.product.stock_for(
        color: item.selected_color,
        size: item.selected_size,
        material: item.selected_material
      )
      
      next unless stock
      
      stock.release!(item.quantity)
    end
  end
end 