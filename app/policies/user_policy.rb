class UserPolicy < ApplicationPolicy
  def index?
    admin?
  end

  def show?
    admin?
  end

  def create?
    admin?
  end

  def update?
    admin? || owner?
  end

  def destroy?
    admin? && !owner?
  end

  class Scope < Scope
    def resolve
      return scope.all if user&.admin?

      scope.where(id: user.id)
    end
  end

  private

  def admin?
    user&.admin?
  end

  def owner?
    user.present? && record.present? && record.id == user.id
  end
end