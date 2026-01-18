require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "should be valid with valid attributes" do
    assert @user.valid?
  end

  test "should save a valid user" do
    assert @user.save
  end

  test "email_address should be present" do
    @user.email_address = "   "
    assert_not @user.valid?
    assert_includes @user.errors[:email_address], "can't be blank"
  end

  test "email_address should not be nil" do
    @user.email_address = nil
    assert_not @user.valid?
    assert_includes @user.errors[:email_address], "can't be blank"
  end

  test "email_address should accept valid formats" do
    valid_addresses = %w[
      user@example.com
      USER@foo.COM
      A_US-ER@foo.bar.org
      first.last@foo.jp
      alice+bob@baz.cn
      test_user@example.co.uk
    ]

    valid_addresses.each do |valid_address|
      @user.email_address = valid_address
      assert @user.valid?, "#{valid_address.inspect} should be valid"
    end
  end

  test "email_address should reject invalid formats" do
    invalid_addresses = %w[
      user@example,com
      user_at_foo.org
      user.name@example.
      foo@bar_baz.com
      foo@bar+baz.com
      user@example..com
      @example.com
      user@
    ]

    invalid_addresses.each do |invalid_address|
      @user.email_address = invalid_address
      assert_not @user.valid?, "#{invalid_address.inspect} should be invalid"
    end
  end

  test "email_address should be unique" do
    duplicate_user = @user.dup
    @user.save!

    assert_not duplicate_user.valid?
    assert_includes duplicate_user.errors[:email_address], "has already been taken"
  end

  test "email_address uniqueness should be case-insensitive" do
    @user.email_address = "Test@Example.COM"
    @user.save!

    duplicate_user = User.new(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not duplicate_user.valid?
    assert_includes duplicate_user.errors[:email_address], "has already been taken"
  end

  test "email_address should be normalized to lowercase" do
    mixed_case_email = "TeSt@ExAmPlE.CoM"
    @user.email_address = mixed_case_email
    @user.save!

    assert_equal "test@example.com", @user.reload.email_address
  end

  test "email_address should strip whitespace" do
    @user.email_address = "  test@example.com  "
    @user.save!

    assert_equal "test@example.com", @user.reload.email_address
  end

  test "email_address should strip whitespace and downcase" do
    @user.email_address = "  TeSt@ExAmPlE.CoM  "
    @user.save!

    assert_equal "test@example.com", @user.reload.email_address
  end

  test "password should be present on create" do
    user = User.new(email_address: "test@example.com")
    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "password should have minimum length of 6" do
    @user.password = @user.password_confirmation = "a" * 5
    assert_not @user.valid?
    assert_includes @user.errors[:password], "is too short (minimum is 6 characters)"
  end

  test "password should accept exactly 6 characters" do
    @user.password = @user.password_confirmation = "a" * 6
    assert @user.valid?
  end

  test "password should accept more than 6 characters" do
    @user.password = @user.password_confirmation = "a" * 50
    assert @user.valid?
  end

  test "password should not be required on update if not changed" do
    @user.save!
    @user.email_address = "newemail@example.com"

    assert @user.valid?
    assert @user.save
  end

  test "password should be validated when changed on update" do
    @user.save!
    @user.password = "short"

    assert_not @user.valid?
    assert_includes @user.errors[:password], "is too short (minimum is 6 characters)"
  end

  test "authenticated user should authenticate with correct password" do
    @user.save!
    assert @user.authenticate("password123")
  end

  test "authenticated user should not authenticate with incorrect password" do
    @user.save!
    assert_not @user.authenticate("wrongpassword")
  end

  test "should have many sessions" do
    assert_respond_to @user, :sessions
  end

  test "should destroy associated sessions when user is destroyed" do
    @user.save!
    @user.sessions.create!(ip_address: "127.0.0.1", user_agent: "Test")

    assert_difference "Session.count", -1 do
      @user.destroy
    end
  end

  test "should have one address" do
    assert_respond_to @user, :address
  end

  test "should destroy associated address when user is destroyed" do
    @user.save!
    @user.create_address!(
      street: "123 Main St",
      city: "New York",
      zip: "10001"
    )

    assert_difference "Address.count", -1 do
      @user.destroy
    end
  end

  test "should accept nested attributes for address" do
    user = User.new(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123",
      address_attributes: {
        street: "123 Main St",
        city: "New York",
        zip: "10001"
      }
    )

    assert user.save
    assert_not_nil user.address
    assert_equal "123 Main St", user.address.street
  end

  test "fixtures should be valid" do
    assert users(:one).valid?
    assert users(:two).valid?
  end

  test "fixture users should authenticate" do
    user = users(:one)
    assert user.authenticate("password")
  end
end
