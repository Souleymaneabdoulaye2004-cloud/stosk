class ProductsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product, only: %i[ show edit update destroy ]

  # GET /products or /products.json
  def index
    authorize Product
    @products = Product.all
    @pagy, @products = pagy(@products.order(created_at: :desc))
    @products = @products.decorate
  end

  # GET /products/1 or /products/1.json
  def show
  end

  # GET /products/new
  def new
    authorize Product
    @product = Product.new
  end

  # GET /products/1/edit
  def edit
  end

  # POST /products or /products.json
  def create
    authorize Product
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to @product, notice: "Produit #{ @product.name} créé avec succés" }
        format.json { render :show, status: :created, location: @product }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /products/1 or /products/1.json
  def update
    authorize @product

    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to @product, notice: "Produit #{ @product.name} mise à jour avec succés", status: :see_other }
        format.json { render :show, status: :ok, location: @product }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /products/1 or /products/1.json
  def destroy
    @product.destroy!

    respond_to do |format|
      format.html { redirect_to products_path, notice: "Produit #{@product.name} effacer avec succés", status: :see_other }
      format.json { head :no_content }
    end
  end

  def export
  authorize Product
  @products = Product.all

  csv = CSV.generate do |csv|
    csv << ["Nom", "Référence", "Stock", "Prix"]

    @products.each do |p|
      csv << [p.name, p.reference, p.current_stock, p.price]
    end
  end

  send_data csv, filename: "stocks.csv"
end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_product
      authorize @product
      @product = Product.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def product_params
      params.require(:product).permit(:name, :description, :price, :minimum_stock, :current_stock).merge(user: current_user)
    end
end
