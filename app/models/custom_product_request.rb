class CustomProductRequest < ApplicationRecord
  has_many :order_items
  has_one :product # The product created from this request if approved
  belongs_to :user, optional: true
  
  # Active Storage attachments
  has_many_attached :reference_images
  
  validates :name, presence: true
  validates :estimated_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :status, presence: true, inclusion: { in: %w[pending_review price_set approved rejected cancelled] }
  validates :contact_phone, presence: true, unless: :user_id?, on: :create
  validates :contact_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, unless: :user_id?, on: :create

  # Image validations
  validate :reference_images_content_type
  validate :reference_images_size

  # Default values
  attribute :status, :string, default: 'pending_review'

  # Scopes
  scope :pending, -> { where(status: 'pending_review') }
  scope :price_set, -> { where(status: 'price_set') }
  scope :approved, -> { where(status: 'approved') }
  scope :rejected, -> { where(status: 'rejected') }

  def set_price!(price)
    return false unless pending?
    return false if price <= 0

    transaction do
      update_columns(
        status: 'price_set',
        estimated_price: price
      )
    end
  end

  def approve!(price = nil)
    return false unless pending? || price_set?
    
    # Use provided price or existing estimated_price
    final_price = price || estimated_price
    return false unless final_price && final_price > 0
    
    update!(status: 'approved', estimated_price: final_price)
  end

  def reject!
    return false unless pending? || price_set?
    update!(status: 'rejected')
  end

  def pending?
    status == 'pending_review'
  end

  def price_set?
    status == 'price_set'
  end

  def approved?
    status == 'approved'
  end

  def rejected?
    status == 'rejected'
  end

  def contact_info
    if user_id?
      user.email_address
    else
      contact_email
    end
  end

  # Get reference image URLs for API responses
  def reference_image_urls
    reference_images.attached? ? reference_images.map { |image| Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true) } : []
  end

  private

  def reference_images_content_type
    return unless reference_images.attached?

    reference_images.each do |image|
      unless image.content_type.in?(['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp'])
        errors.add(:reference_images, 'must be a JPEG, PNG, GIF, or WebP image')
      end
    end
  end

  def reference_images_size
    return unless reference_images.attached?

    reference_images.each do |image|
      if image.byte_size > 5.megabytes
        errors.add(:reference_images, 'must be less than 5MB each')
      end
    end
  end
end 