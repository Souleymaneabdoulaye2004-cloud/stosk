class Product < ApplicationRecord
  belongs_to :user
  has_many :stock_movements, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :current_stock, numericality: { greater_than_or_equal_to: 0 }
  validates :minimum_stock, numericality: { greater_than_or_equal_to: 0 }

  # ALIAS POUR LES VUES (Fix NoMethodError)
  # Ces méthodes permettent d'utiliser product.quantity dans tes vues 
  # sans changer le nom de la colonne en base de données.
  def quantity
    current_stock
  end

  def low_stock_threshold
    minimum_stock
  end

  def category
    # Si tu n'as pas encore de table Category, on renvoie une valeur par défaut 
    # pour éviter l'erreur image_d4435c.png
    "Général"
  end

  # RECHERCHE
  def self.search(query)
    return all.order(created_at: :desc) if query.blank?
    
    results = all
    if query[:query].present?
      search_term = "%#{query[:query].downcase}%"
      results = results.where("LOWER(name) LIKE :term OR LOWER(description) LIKE :term", term: search_term)
    end
    
    # Filtres de dates
    results = results.where("created_at >= ?", query[:created_from]) if query[:created_from].present?
    if query[:created_to].present?
      results = results.where("created_at <= ?", Date.parse(query[:created_to]).end_of_day)
    end

    results.order(created_at: :desc)
  end
end