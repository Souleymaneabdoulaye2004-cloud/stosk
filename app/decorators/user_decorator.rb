class UserDecorator < ApplicationDecorator
  delegate_all

  def displayed_user_role
    case object.role
    when "admin"
      "Administrateur"
    when "user"
      "Utilisateur"
    else
      object.role
    end
  end
end
