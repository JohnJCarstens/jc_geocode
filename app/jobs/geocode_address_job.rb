class GeocodeAddressJob < ApplicationJob
  queue_as :default

  # Retry logic for API failures
  retry_on Geocoder::Error, wait: :exponentially_longer, attempts: 3
  retry_on Net::OpenTimeout, wait: 5.seconds, attempts: 3

  discard_on ActiveRecord::RecordNotFound

  def perform(address_id)
    address = Address.find(address_id)

    unless address.geocoding_result&.pending?
      Rails.logger.warn "Geocoding job called but status is not pending for address #{address_id}"
      return
    end

    result = Geocoder.search(address.full_address).first

    if result
      geocoding_attrs = {
        latitude: result.latitude,
        longitude: result.longitude,
        formatted_address: result.address,
        country: result.country,
        state: result.state,
        status: :completed
      }

      address.geocoding_result.update!(geocoding_attrs)

      broadcast_geocoding_complete(address)

      Rails.logger.info "Geocoding successful for Address ID #{address_id}"
    else
      address.geocoding_result.update!(status: :failed)
      broadcast_geocoding_failed(address)
      Rails.logger.warn "Geocoding failed for Address ID #{address_id}: No results found"
    end
  rescue StandardError => e
    if executions >= self.class.retry_attempts
      address.geocoding_result.update!(status: :failed)
      broadcast_geocoding_failed(address)
    end

    Rails.logger.error "Geocoding failed for Address ID #{address_id}: #{e.message}"
  end

  private

  def broadcast_geocoding_complete(address)
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{address.user_id}",
      target: "address_#{address.id}_geocoding",
      partial: "users/geocoding_result",
      locals: { address: address }
    )
  end

  def broadcast_geocoding_failed(address)
    Turbo::StreamsChannel.broadcast_replace_to(
      "user_#{address.user_id}",
      target: "address_#{address.id}_geocoding",
      partial: "users/geocoding_result",
      locals: { address: address }
    )
  end
end
