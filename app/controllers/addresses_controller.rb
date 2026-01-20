class AddressesController < ApplicationController
  before_action :set_address, only: [ :edit, :update, :geocode ]

  def edit
  end

  def update
    if @address.update(address_params)
      redirect_to user_profile_path, notice: t("address.messages.updated")
    else
      flash.now[:alert] = @address.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  def geocode
    @address.geocode_async
    redirect_to user_profile_path, notice: t("address.messages.geocoding_job_queued")
  end

  private

  def address_params
    params.require(:address).permit(:street, :city, :zip)
  end

  def set_address
    @address = Address.find params[:id]
    # Ensure user can only access their own address
    if @address.user != Current.user
      redirect_to root_path, alert: t("address.messages.unauthorized")
    end
  end
end
