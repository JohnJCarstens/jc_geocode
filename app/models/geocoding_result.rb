class GeocodingResult < ApplicationRecord
  belongs_to :address

  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :latitude, :longitude, presence: true, if: :completed?
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, if: :completed?
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, if: :completed?
end
