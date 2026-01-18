class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  has_one :address, dependent: :destroy
  accepts_nested_attributes_for :address

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i
  validates :email_address, presence: true, uniqueness: true, format: { with: VALID_EMAIL_REGEX }
  validates :password, presence: true, length: { minimum: 6 }, if: :password_digest_changed?
end
