class Product < ApplicationRecord
  belongs_to :category
  belongs_to :custom_product_request, optional: true
  has_many :stocks, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error

  # Active Storage for images
  has_many_attached :images

  # Validations
  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :sku, presence: true, uniqueness: true
  validates :is_active, inclusion: { in: [true, false] }
  validates :is_featured, inclusion: { in: [true, false] }
  validates :category, presence: true
  validate :category_must_be_active
  validate :validate_images

  # Callbacks
  before_validation :generate_sku, on: :create

  # Scopes
  scope :active, -> { where(is_active: true) }
  scope :featured, -> { where(is_featured: true) }
  scope :by_category, ->(category_id) { where(category_id: category_id) }

  # Stock-related methods
  def total_quantity
    stocks.sum(:quantity)
  end
  
  def available_stocks
    stocks.in_stock
  end
  
  def stock_for(color: nil, size: nil, material: nil)
    stocks.find_by(
      color: color,
      size: size, 
      material: material
    )
  end
  
  def has_stocks?
    stocks.exists?
  end
  
  def in_stock?
    total_quantity > 0
  end
  
  def available_colors
    stocks.pluck(:color).compact.uniq
  end
  
  def available_sizes
    stocks.pluck(:size).compact.uniq
  end
  
  def available_materials
    stocks.pluck(:material).compact.uniq
  end

  def featured?
    is_featured
  end

  def toggle_status!
    update!(is_active: !is_active)
  end

  def toggle_featured!
    update!(is_featured: !is_featured)
  end

  private

  def generate_sku
    return if sku.present?
    
    # Get category prefix (first 3 letters)
    category_prefix = category.name.upcase.gsub(/[^A-Z]/, '')[0..2] || 'PRD'
    
    # Find the last product with this category prefix
    last_product = Product.where("sku LIKE ?", "#{category_prefix}-%")
                         .order(:sku)
                         .last
    
    sequence = if last_product
                 # Extract sequence number and increment
                 last_product.sku.split('-').last.to_i + 1
               else
                 1
               end
    
    self.sku = "#{category_prefix}-#{sequence.to_s.rjust(4, '0')}"
  end

  def category_must_be_active
    if category.present? && !category.is_active?
      errors.add(:category, "must be active")
    end
  end

  def validate_images
    return unless images.attached?

    images.each do |image|
      # Debug: Log the actual MIME type being detected
      Rails.logger.info "Image MIME type detected: #{image.content_type} for file: #{image.filename}"
      
      # Validate content type - more comprehensive MIME type checking
      valid_types = %w[
        image/jpeg 
        image/jpg 
        image/pjpeg
        image/png 
        image/gif 
        image/webp
        image/avif
      ]
      
      unless image.content_type.in?(valid_types)
        Rails.logger.error "Invalid MIME type: #{image.content_type} for file: #{image.filename}"
        errors.add(:images, "must be a valid image format (JPEG, JPG, PNG, GIF, WebP). Detected: #{image.content_type}")
      end

      # Validate file size (max 5MB per image)
      if image.byte_size > 5.megabytes
        errors.add(:images, "must be less than 5MB")
      end
    end

    # Limit number of images
    if images.size > 10
      errors.add(:images, "cannot have more than 10 images")
    end
  end
end 