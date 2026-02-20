class ProductDecorator < ApplicationDecorator
  delegate_all

  # Redirige 'quantity' vers 'current_stock' pour le tableau
  def quantity
    object.current_stock || 0
  end

  # Redirige 'low_stock_threshold' vers 'minimum_stock'
  def low_stock_threshold
    object.minimum_stock || 5
  end

  # Ajoute une méthode category par défaut si elle n'existe pas
  def category
    object.respond_to?(:category) ? object.category : "Général"
  end
end