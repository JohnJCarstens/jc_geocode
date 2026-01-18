require "test_helper"

class AddressesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @address = addresses(:one)
    @user = users(:one)
    sign_in_as(@user)
  end

  test "should get edit" do
    get edit_address_path(@address)
    assert_response :success
    assert_select "form"
  end

  test "should respond not found when editing non-existent address" do
    get edit_address_path(id: 99999)
    assert_response :not_found
  end

  test "should update address with valid params" do
    patch address_path(@address), params: {
      address: {
        street: "456 New Street",
        city: "Boston",
        zip: "02101"
      }
    }

    assert_redirected_to user_profile_path(locale: I18n.locale)
    assert_equal "Address was successfully updated.", flash[:notice]

    @address.reload
    assert_equal "456 New Street", @address.street
    assert_equal "Boston", @address.city
    assert_equal "02101", @address.zip
  end

  test "should render edit with alert when update fails" do
    patch address_path(@address), params: {
      address: { street: "", city: "", zip: "" }
    }

    assert_response :unprocessable_entity
    assert_not_nil flash[:alert]
  end

  test "should only permit allowed parameters" do
    patch address_path(@address), params: {
      address: {
        street: "123 Safe Street",
        city: "Portland",
        zip: "97201",
        dangerous_param: "should not be permitted"
      }
    }

    @address.reload
    assert_equal "123 Safe Street", @address.street
    assert_equal "Portland", @address.city
    assert_equal "97201", @address.zip
  end

  test "should respond not found when updating non-existent address" do
    patch address_path(id: 99999), params: {
      address: { street: "123 Street", city: "City", zip: "12345" }
    }
    assert_response :not_found
  end

  test "should enqueue geocoding job and redirect" do
    Address.any_instance.expects(:geocode_async).once

    post geocode_address_path(@address)

    assert_redirected_to user_profile_path(locale: I18n.locale)
    assert_equal "Geocoding job has been queued.", flash[:notice]
  end

  test "should respond not found when geocoding non-existent address" do
    post geocode_address_path(id: 99999)
    assert_response :not_found
  end

  test "should prevent unauthorized access to another user's address" do
    other_user_address = addresses(:three) 

    get edit_address_path(other_user_address)
    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "You are not authorized to access this address.", flash[:alert]

    patch address_path(other_user_address), params: {
      address: { street: "789 New St", city: "New City", zip: "54321" }
    }
    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "You are not authorized to access this address.", flash[:alert]

    post geocode_address_path(other_user_address)
    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "You are not authorized to access this address.", flash[:alert]
  end
end
