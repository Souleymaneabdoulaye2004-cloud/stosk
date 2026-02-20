class StockMovementService
  def initialize(product:, quantity:, movement_type:, user:)
    @product = product
    @quantity = quantity.to_i
    @movement_type = movement_type
    @user = user
  end

  def call
    ActiveRecord::Base.transaction do
      validate!

      previous = @product.current_stock
      new_stock = compute_new_stock(previous)

      @product.update!(current_stock: new_stock)

      StockMovement.create!(
        product: @product,
        user: @user,
        movement_type: @movement_type,
        quantity: @quantity,
        previous_stock: previous,
        new_stock: new_stock
      )

      check_minimum_stock!

      true
    end
  end

  private

  def validate!
    raise "Quantité invalide" if @quantity <= 0
    raise "Stock insuffisant" if exit? && @product.current_stock < @quantity
  end

  def compute_new_stock(previous)
    case @movement_type
    when "entry"
      previous + @quantity
    when "exit"
      previous - @quantity
    when "adjustment"
      @quantity
    end
  end

  def exit?
    @movement_type == "exit"
  end

  def check_minimum_stock!
    if @product.current_stock <= @product.minimum_stock
      StockAlertWorker.perform_async(@product.id)
    end
  end
end
