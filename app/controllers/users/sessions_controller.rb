# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  layout "home"

  before_action :configure_sign_in_params, only: :create

  # === REDIRECTION === #
  def after_sign_in_path_for(resource)
    stored_location_for(resource) || dashboard_path
  end

  def create
    normalize_login_param
    super
  end

  protected

  def configure_sign_in_params
    devise_parameter_sanitizer.permit(:sign_in, keys: [:login, :email, :phone])
  end

  private

  def normalize_login_param
    return unless params[resource_name].present?

    sign_in_params = params[resource_name]
    sign_in_params[:login] = sign_in_params[:login].presence || sign_in_params[:email].presence || sign_in_params[:phone].presence
    sign_in_params[:login] = sign_in_params[:login].to_s.strip
  end

end