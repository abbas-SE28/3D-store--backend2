class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  # Validations
  validates :product_name, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :total_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validate :validate_stock_availability, on: :create

  # Callbacks
  before_validation :set_product_details, on: :create
  before_validation :set_total_price
  after_create :reserve_stock

  private

  def set_total_price
    if quantity.present? && unit_price.present?
      self.total_price = quantity * unit_price
    end
  end

  def set_product_details
    if product
      self.product_name = product.name
      self.unit_price = product.price
      self.item_type = 'standard'
    end
  end

  def validate_stock_availability
    return unless product
    
    # Find the specific stock for this variant
    stock = product.stock_for(
      color: selected_color,
      size: selected_size,
      material: selected_material
    )
    
    return unless stock
    
    if quantity > stock.quantity
      errors.add(:quantity, "exceeds available stock (#{stock.quantity} available)")
    end
  end

  def reserve_stock
    return unless product
    
    # Find the specific stock for this variant
    stock = product.stock_for(
      color: selected_color,
      size: selected_size,
      material: selected_material
    )
    
    return unless stock
    
    stock.reserve!(quantity)
  end
end 