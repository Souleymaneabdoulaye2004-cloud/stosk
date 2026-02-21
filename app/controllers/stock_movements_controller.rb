class StockMovementsController < AuthentificateController
  layout "application"

  before_action :set_stock_movement, only: %i[ show edit update destroy ]

  # GET /stock_movements or /stock_movements.json
  def index
    authorize StockMovement
    @stock_movements = StockMovement.all
    @pagy, @stock_movements = pagy(@stock_movements.order(created_at: :desc))
    @stock_movements = @stock_movements.decorate
  end

  # GET /stock_movements/1 or /stock_movements/1.json
  def show
  end

  # GET /stock_movements/new
  def new
    authorize StockMovement
    @products = Product.all
    @stock_movement = StockMovement.new
  end

  # GET /stock_movements/1/edit
  def edit
  end

  def create
  authorize StockMovement

  p = stock_movement_params
  product = Product.find(p[:product_id])
  responsible = User.find_by(id: p[:user_id]) || current_user

  StockMovementService.new(
    product: product,
    quantity: p[:quantity],
    movement_type: p[:movement_type],
    user: responsible
  ).call

  redirect_to stock_movements_path, notice: "Mouvement enregistré."
rescue => e
  redirect_back fallback_location: stock_movements_path, alert: e.message
end
  # PATCH/PUT /stock_movements/1 or /stock_movements/1.json
  def update
    respond_to do |format|
      if @stock_movement.update(stock_movement_params)
        format.html { redirect_to @stock_movement, notice: "Mouvement mis à jour.", status: :see_other }
        format.json { render :show, status: :ok, location: @stock_movement }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @stock_movement.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /stock_movements/1 or /stock_movements/1.json
  def destroy
    @stock_movement.destroy!

    respond_to do |format|
      format.html { redirect_to stock_movements_path, notice: "Mouvement supprimé.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def stock_movement_params
    # On retire le .merge(user: current_user) ici car tu l'envoies déjà via le service
    params.require(:stock_movement).permit(:product_id, :user_id, :movement_type, :quantity)
  end
end
