class Stock < ApplicationRecord
  belongs_to :product
  
  validates :sku, presence: true, uniqueness: true
  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :price_adjustment, presence: true, numericality: true
  validates :product_id, uniqueness: { scope: [:color, :size, :material], 
                                      message: "stock combination already exists" }
  
  before_validation :generate_sku, on: :create
  
  scope :in_stock, -> { where('quantity > 0') }
  scope :out_of_stock, -> { where('quantity <= 0') }
  scope :low_stock, ->(threshold = 3) { where('quantity <= ?', threshold) }
  
  def in_stock?
    quantity > 0
  end
  
  def stock_name
    [color, size, material].compact.join(', ')
  end
  
  def final_price
    product.price + price_adjustment
  end
  
  def reduce_quantity!(units)
    return false if quantity < units
    
    with_lock do
      self.quantity -= units
      save!
    end
    true
  end
  
  def increase_quantity!(units)
    with_lock do
      self.quantity += units
      save!
    end
    true
  end
  
  # Cart reservation methods - directly modify actual quantity
  def reserve!(units)
    reduce_quantity!(units)
  end
  
  def release!(units)
    increase_quantity!(units)
  end
  
  private
  
  def generate_sku
    return if sku.present?
    
    base_sku = product.sku
    stock_code = [
      color&.first&.upcase,
      size&.upcase,
      material&.first&.upcase
    ].compact.join('')
    
    self.sku = "#{base_sku}-#{stock_code}"
  end
end
