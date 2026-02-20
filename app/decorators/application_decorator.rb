class ApplicationDecorator < Draper::Decorator
  def displayed_created_at
    object.created_at.strftime("%d %b %Y")
  end

  def displayed_created_by
    object.user.username if object.respond_to?(:user) && object.user.present?
  end
end
