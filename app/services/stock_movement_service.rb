# Service objet responsable de l'enregistrement d'un mouvement et de la mise à jour
# du stock du produit associé. Le contrôleur instancie cette classe puis appelle
# #call, la logique métier est isolée ici afin de pouvoir la tester indépendamment.

class StockMovementService
  class Error < StandardError; end
  class InvalidQuantity < Error; end
  class InsufficientStock < Error; end
  class UnknownMovementType < Error; end

  def initialize(product:, quantity:, movement_type:, user:)
    @product       = product
    @quantity      = quantity.to_i
    @movement_type = movement_type.to_s
    @user          = user
  end

  # Exécute le traitement : validations, calcul des stocks et persistence.
  # Retourne l'instance créée de StockMovement.
  def call
    validate!

    previous = @product.current_stock.to_i
    new_stock = compute_new_stock(previous)

    StockMovement.create!(
      product:        @product,
      user:           @user,
      movement_type:  @movement_type,
      quantity:       @quantity,
      previous_stock: previous,
      new_stock:      new_stock
    ).tap do
      @product.update!(current_stock: new_stock)
    end
  end

  private

  def validate!
    raise InvalidQuantity, "Quantité invalide" if @quantity <= 0

    if @movement_type == "exit" && @product.current_stock.to_i < @quantity
      raise InsufficientStock, "Stock insuffisant"
    end

    unless %w[entry exit].include?(@movement_type)
      raise UnknownMovementType, "Type de mouvement inconnu"
    end
  end

  def compute_new_stock(previous)
    case @movement_type
    when "entry" then previous + @quantity
    when "exit"  then previous - @quantity
    else
      # Should never arriver grâce à validate! mais on prépare quand même
      raise UnknownMovementType, "Type de mouvement inconnu"
    end
  end
end
