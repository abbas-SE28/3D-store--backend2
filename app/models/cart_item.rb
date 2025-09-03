class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  # Validations
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validate :validate_stock_availability, on: :create
  validate :validate_product_options

  # Callbacks
  before_validation :set_unit_price, on: :create
  after_create :reserve_stock
  before_destroy :release_stock

  def total_price
    quantity * unit_price
  end

  def reserve_stock
    return unless should_manage_stock?
    
    # Find the specific stock variant based on selected attributes
    stock = find_matching_stock
    return unless stock
    
    stock.with_lock do
      if stock.reserve!(quantity)
        true
      else
        errors.add(:quantity, "exceeds available stock")
        raise ActiveRecord::Rollback
      end
    end
  end

  def release_stock
    return unless should_manage_stock?
    
    # Find the specific stock variant based on selected attributes
    stock = find_matching_stock
    return unless stock
    
    stock.release!(quantity)
  end

  private

  def should_manage_stock?
    product.present?
  end

  def set_unit_price
    self.unit_price = product.price if product.present?
  end

  def validate_stock_availability
    return unless should_manage_stock?
    
    stock = find_matching_stock
    if stock.nil?
      errors.add(:base, "Selected variant is not available")
      return
    end
    
    if quantity > stock.quantity
      errors.add(:quantity, "exceeds available stock (#{stock.quantity} available)")
    end
  end

  def validate_product_options
    return unless product.present?

    if selected_color.present? && !product.available_colors.include?(selected_color)
      errors.add(:selected_color, "is not available")
    end

    if selected_size.present? && !product.available_sizes.include?(selected_size)
      errors.add(:selected_size, "is not available")
    end

    if selected_material.present? && !product.available_materials.include?(selected_material)
      errors.add(:selected_material, "is not available")
    end
  end

  def find_matching_stock
    return nil unless product.present?
    
    product.stock_for(
      color: selected_color,
      size: selected_size,
      material: selected_material
    )
  end
end 