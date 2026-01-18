require "test_helper"

class GeocodingResultTest < ActiveSupport::TestCase
  def setup
    @address = addresses(:three)
  end

  test "should have pending status by default" do
    result = GeocodingResult.new(address: @address)
    assert result.pending?
  end

  test "should allow completed status" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 40.7128,
      longitude: -74.0060
    )
    assert result.completed?
  end

  test "should allow failed status" do
    result = GeocodingResult.new(address: @address, status: :failed)
    assert result.failed?
  end

  test "completed status should require latitude" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      longitude: -74.0060
    )
    assert_not result.valid?
    assert_includes result.errors[:latitude], "can't be blank"
  end

  test "completed status should require longitude" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 40.7128
    )
    assert_not result.valid?
    assert_includes result.errors[:longitude], "can't be blank"
  end

  test "completed status should be valid with latitude and longitude" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 40.7128,
      longitude: -74.0060
    )
    assert result.valid?
  end

  test "should reject latitude below -90" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: -90.1,
      longitude: 0
    )
    assert_not result.valid?
    assert_includes result.errors[:latitude], "must be greater than or equal to -90"
  end

  test "should accept latitude of -90" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: -90,
      longitude: 0
    )
    assert result.valid?
  end

  test "should reject latitude above 90" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 90.1,
      longitude: 0
    )
    assert_not result.valid?
    assert_includes result.errors[:latitude], "must be less than or equal to 90"
  end

  test "should accept latitude of 90" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 90,
      longitude: 0
    )
    assert result.valid?
  end

  test "should reject longitude below -180" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 0,
      longitude: -180.1
    )
    assert_not result.valid?
    assert_includes result.errors[:longitude], "must be greater than or equal to -180"
  end

  test "should accept longitude of -180" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 0,
      longitude: -180
    )
    assert result.valid?
  end

  test "should reject longitude above 180" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 0,
      longitude: 180.1
    )
    assert_not result.valid?
    assert_includes result.errors[:longitude], "must be less than or equal to 180"
  end

  test "should accept longitude of 180" do
    result = GeocodingResult.new(
      address: @address,
      status: :completed,
      latitude: 0,
      longitude: 180
    )
    assert result.valid?
  end

  test "failed status should not require latitude and longitude" do
    result = GeocodingResult.new(address: @address, status: :failed)
    assert result.valid?
  end

  test "failed status should allow latitude and longitude if present" do
    result = GeocodingResult.new(
      address: @address,
      status: :failed,
      latitude: 40.7128,
      longitude: -74.0060
    )
    assert result.valid?
  end
end
