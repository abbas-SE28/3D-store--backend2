class Category < ApplicationRecord
  # Active Storage for category image
  has_one_attached :image

  validates :name, presence: true, uniqueness: true
  validates :is_active, inclusion: { in: [true, false] }
  validate :validate_image

  scope :active, -> { where(is_active: true) }

  def toggle_status!
    update!(is_active: !is_active)
  end

  private

  def validate_image
    return unless image.attached?

    # Validate content type
    unless image.content_type.in?(%w[image/jpeg image/jpg image/png image/gif image/webp])
      errors.add(:image, "must be a valid image format (JPEG, PNG, GIF, WebP)")
    end

    # Validate file size (max 5MB)
    if image.byte_size > 5.megabytes
      errors.add(:image, "must be less than 5MB")
    end
  end
end