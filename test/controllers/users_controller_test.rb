require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
  end

  test "should get new when not authenticated" do
    get new_user_url
    assert_response :success
    assert_select "form"
  end

  test "should redirect new to root when authenticated" do
    sign_in_as(@user)
    get new_user_url
    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "You are already signed in.", flash[:alert]
  end

  test "should create user with valid params" do
    assert_difference("User.count", 1) do
      post users_url, params: {
        user: {
          email_address: "newuser@example.com",
          password: "password123",
          password_confirmation: "password123",
          address_attributes: {
            street: "123 Main St",
            city: "Springfield",
            zip: "12345"
          }
        }
      }
    end

    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "Account created successfully. Please sign in.", flash[:notice]
  end

  test "should not create user with invalid params" do
    assert_no_difference("User.count") do
      post users_url, params: {
        user: {
          email_address: "",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_not_nil flash.now[:alert]
  end

  test "should not create user with mismatched passwords" do
    assert_no_difference("User.count") do
      post users_url, params: {
        user: {
          email_address: "newuser@example.com",
          password: "password123",
          password_confirmation: "different_password",
          address_attributes: {
            street: "123 Main St",
            city: "Springfield",
            zip: "12345"
          }
        }
      }
    end

    assert_response :unprocessable_entity
    assert_not_nil flash.now[:alert]
  end

  test "should redirect create to root when authenticated" do
    sign_in_as(@user)

    assert_no_difference("User.count") do
      post users_url, params: {
        user: {
          email_address: "newuser@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_redirected_to root_path(locale: I18n.locale)
    assert_equal "You are already signed in.", flash[:alert]
  end

  test "should accept nested address attributes" do
    post users_url, params: {
      user: {
        email_address: "user_with_address@example.com",
        password: "password123",
        password_confirmation: "password123",
        address_attributes: {
          street: "456 Oak Ave",
          city: "Portland",
          zip: "97201"
        }
      }
    }

    user = User.find_by(email_address: "user_with_address@example.com")
    assert_not_nil user
    assert_not_nil user.address
    assert_equal "456 Oak Ave", user.address.street
    assert_equal "Portland", user.address.city
    assert_equal "97201", user.address.zip
  end

  test "should show current user when authenticated" do
    sign_in_as(@user)
    get user_profile_url
    assert_response :success
    assert_select "body", text: /#{@user.email_address}/
  end

  test "should not show user when not authenticated" do
    get user_profile_url
    assert_response :redirect
  end
end
