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

  # POST /stock_movements or /stock_movements.json
  def create
    authorize StockMovement
    product = Product.find(params[:product_id])
    
    Stock::MovementService.new(
      product: product,
      quantity: params[:quantity],
      movement_type: params[:movement_type],
      user: current_user
    ).call

    redirect_to product_path(product), notice: "Mouvement enregistré."
  rescue => e
    redirect_back fallback_location: products_path, alert: e.message
  end

  # PATCH/PUT /stock_movements/1 or /stock_movements/1.json
  def update
    respond_to do |format|
      if @stock_movement.update(stock_movement_params)
        format.html { redirect_to @stock_movement, notice: "Stock movement was successfully updated.", status: :see_other }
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
      format.html { redirect_to stock_movements_path, notice: "Stock movement was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_stock_movement
      authorize  @stock_movement
      @stock_movement = StockMovement.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def stock_movement_params
      params.require(:stock_movement).permit(:product_id, :movement_type, :quantity, :previous_stock, :new_stock).merge(user: current_user)
    end
end
