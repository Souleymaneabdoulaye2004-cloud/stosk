class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: %i[edit update destroy]
  
  def index
    authorize User
    users = policy_scope(User).order(created_at: :desc)
    @pagy, @users = pagy(users)
    @users = @users.decorate
  end

  def new
    authorize User
    @user = User.new
  end

  def create
    authorize User
    @user = User.new(user_params)

    if @user.save
      redirect_to users_path, notice: "User was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_update_params)
      redirect_to users_path, notice: "User was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to users_path, notice: "User was successfully deleted.", status: :see_other
  end

  private

  def set_user
    @user = User.find(params.expect(:id))
    authorize @user
  end

  def user_params
    params.require(:user).permit(:email, :phone, :password, :password_confirmation, :role, :username)
  end

  def user_update_params
    permitted = params.require(:user).permit(:email, :phone, :role, :username, :password, :password_confirmation)

    if permitted[:password].blank?
      permitted.except(:password, :password_confirmation)
    else
      permitted
    end
  end
end
