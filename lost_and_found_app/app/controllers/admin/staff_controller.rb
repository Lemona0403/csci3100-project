class Admin::StaffController < ApplicationController
  before_action :require_login
  before_action :require_admin

  def index
    redirect_to users_path
  end

  def new
    @user = User.new
    @facilities = Facility.order(:name)
  end

  def create
    @user = User.new(staff_params)
    @user.role = :staff

    if @user.save
      redirect_to admin_staff_index_path, notice: "Staff was successfully created."
    else
      @facilities = Facility.order(:name)
      render :new, status: :unprocessable_content
    end
  end

  private

  def staff_params
    params.require(:user).permit(:email, :name, :password, :password_confirmation, :facility_id)
  end
end