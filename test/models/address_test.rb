require "test_helper"

class AddressTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  setup do
    @user = users(:three)
    @address = @user.address
  end

  test "valid address with all required fields" do
    assert @address.valid?
  end

  test "invalid without street" do
    @address.street = nil
    assert_not @address.valid?
    assert_includes @address.errors[:street], "can't be blank"
  end

  test "invalid without city" do
    @address.city = nil
    assert_not @address.valid?
    assert_includes @address.errors[:city], "can't be blank"
  end

  test "invalid without zip" do
    @address.zip = nil
    assert_not @address.valid?
    assert_includes @address.errors[:zip], "can't be blank"
  end

  test "geocodes async on create" do
    assert_enqueued_with(job: GeocodeAddressJob) do
      new_user = User.create!(
        email_address: "newuser@example.com",
        password: "password123",
        password_confirmation: "password123"
      )
      new_user.create_address!(
        street: "456 Oak Ave",
        city: "San Francisco",
        zip: "94102"
      )
    end
  end

  test "geocodes async on update when street changes" do
    assert_enqueued_with(job: GeocodeAddressJob) do
      @address.update(street: "456 Oak Ave")
    end
  end

  test "geocodes async on update when city changes" do
    assert_enqueued_with(job: GeocodeAddressJob) do
      @address.update(city: "Shelbyville")
    end
  end

  test "geocodes async on update when zip changes" do
    assert_enqueued_with(job: GeocodeAddressJob) do
      @address.update(zip: "54321")
    end
  end

  test "does not geocode async when non-address fields change" do
    assert_no_enqueued_jobs(only: GeocodeAddressJob) do
      @address.update(updated_at: Time.current)
    end
  end

  test "geocoded? returns true when geocoding result is completed" do
    @address.create_geocoding_result(status: :completed)

    assert @address.geocoded?
  end

  test "geocoded? returns false when geocoding result is not completed" do
    @address.create_geocoding_result(status: :pending)

    assert_not @address.geocoded?
  end

  test "geocoded? returns false when no geocoding result exists" do
    assert_not @address.geocoded?
  end

  test "geocoding_in_progress? returns true when status is pending" do
    @address.create_geocoding_result(status: :pending)

    assert @address.geocoding_in_progress?
  end

  test "geocoding_in_progress? returns false when status is not pending" do
    @address.create_geocoding_result(status: :completed)

    assert_not @address.geocoding_in_progress?
  end

  test "geocoding_in_progress? returns false when no geocoding result exists" do
    assert_not @address.geocoding_in_progress?
  end

  test "geocoding_failed? returns true when status is failed" do
    @address.create_geocoding_result(status: :failed)

    assert @address.geocoding_failed?
  end

  test "geocoding_failed? returns false when status is not failed" do
    @address.create_geocoding_result(status: :completed)

    assert_not @address.geocoding_failed?
  end

  test "geocoding_failed? returns false when no geocoding result exists" do
    assert_not @address.geocoding_failed?
  end

  test "full_address returns formatted address string" do
    assert_equal "456 Oak Avenue, Apt 5B, San Francisco, 94102", @address.full_address
  end
end
