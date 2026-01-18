require "test_helper"

class GeocodeAddressJobTest < ActiveJob::TestCase
  setup do
    @user = users(:one)
    @address = addresses(:one)
    @geocoding_result = geocoding_results(:pending)
    @address.update!(geocoding_result: @geocoding_result)
  end

  test "successfully geocodes address with valid result" do
    mock_result = mock
    mock_result.stubs(:latitude).returns(40.7128)
    mock_result.stubs(:longitude).returns(-74.0060)
    mock_result.stubs(:address).returns("123 Main St, New York, NY 10001")
    mock_result.stubs(:country).returns("United States")
    mock_result.stubs(:state).returns("New York")

    Geocoder.stubs(:search).returns([ mock_result ])
    Turbo::StreamsChannel.stubs(:broadcast_replace_to)

    GeocodeAddressJob.perform_now(@address.id)

    @geocoding_result.reload

    assert_equal 40.7128, @geocoding_result.latitude
    assert_equal(-74.0060, @geocoding_result.longitude)
    assert_equal "123 Main St, New York, NY 10001", @geocoding_result.formatted_address
    assert_equal "United States", @geocoding_result.country
    assert_equal "New York", @geocoding_result.state
    assert_equal "completed", @geocoding_result.status
  end

  test "updates status to failed when no geocoding results found" do
    Geocoder.stubs(:search).returns([])
    Turbo::StreamsChannel.stubs(:broadcast_replace_to)

    GeocodeAddressJob.perform_now(@address.id)

    @geocoding_result.reload
    assert_equal "failed", @geocoding_result.status
  end

   test "broadcasts turbo stream on successful geocoding" do
    mock_result = mock
    mock_result.stubs(:latitude).returns(40.7128)
    mock_result.stubs(:longitude).returns(-74.0060)
    mock_result.stubs(:address).returns("123 Main St, New York, NY 10001")
    mock_result.stubs(:country).returns("United States")
    mock_result.stubs(:state).returns("New York")

    Geocoder.stubs(:search).returns([ mock_result ])

    Turbo::StreamsChannel.expects(:broadcast_replace_to).with(
      "user_#{@address.user_id}",
      target: "address_#{@address.id}_geocoding",
      partial: "users/geocoding_result",
      locals: { address: @address }
    )

    GeocodeAddressJob.perform_now(@address.id)
  end

  test "broadcasts turbo stream on failed geocoding" do
    Geocoder.stubs(:search).returns([])

    Turbo::StreamsChannel.expects(:broadcast_replace_to).with(
      "user_#{@address.user_id}",
      target: "address_#{@address.id}_geocoding",
      partial: "users/geocoding_result",
      locals: { address: @address }
    )

    GeocodeAddressJob.perform_now(@address.id)
  end
end
