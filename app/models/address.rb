class Address < ApplicationRecord
  belongs_to :user
  has_one :geocoding_result, dependent: :destroy

  validates :street, :city, :zip, presence: true

  after_commit :geocode_async, on: [ :create, :update ], if: :should_geocode?

  def geocode_async
    if geocoding_result
      geocoding_result.update(status: :pending)
    else
      create_geocoding_result(status: :pending)
    end

    GeocodeAddressJob.perform_later(id)
  end

  def geocoded?
    geocoding_result&.completed?
  end

  def geocoding_in_progress?
    geocoding_result&.pending?
  end

  def geocoding_failed?
    geocoding_result&.failed?
  end

  def full_address
    "#{street}, #{city}, #{zip}"
  end

  def should_geocode?
    saved_change_to_street? || saved_change_to_city? || saved_change_to_zip?
  end
end
