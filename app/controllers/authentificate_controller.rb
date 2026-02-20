class AuthentificateController < ApplicationController
  layout "application"

  before_action :authenticate_user!
end