class UsersController < ApplicationController
  allow_unauthenticated_access only: [ :new, :create ]
  before_action :redirect_if_authenticated, only: [ :new, :create ]

  def new
    @user = User.new
    @user.build_address
  end

  def show
    @user = Current.user
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to root_path, notice: t("users.messages.account_created")
    else
      flash.now[:alert] = @user.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  private
    def user_params
      params.require(:user).permit(
        :email_address, :password, :password_confirmation,
        address_attributes: [ :street, :city, :zip ])
    end

    def redirect_if_authenticated
      redirect_to root_path, alert: t("users.messages.already_signed_in") if authenticated?
    end
end
