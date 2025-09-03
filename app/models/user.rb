class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :orders, dependent: :nullify

  validates :email_address, presence: true, uniqueness: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :preferred_locale, inclusion: { in: %w[en ar], message: "must be either 'en' or 'ar'" }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :first_name, with: ->(name) { name.strip.titleize }
  normalizes :last_name, with: ->(name) { name.strip.titleize }

  def as_json(opts = {})
    super(opts.merge(except: [:password_digest, :updated_at]))
  end
  
  enum :role, [:subscriber, :admin]
end
