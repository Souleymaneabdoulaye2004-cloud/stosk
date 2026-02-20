class ProductsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product, only: %i[ show edit update destroy ]

  def index
    authorize Product
    @products = Product.all
    @pagy, @products = pagy(@products.order(created_at: :desc))
    @products = @products.decorate
  end

  def show
  end

  def new
    authorize Product
    @product = Product.new
  end

  def edit
  end

  def create
    authorize Product
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to @product, notice: "Produit #{@product.name} créé avec succès." }
        format.json { render :show, status: :created, location: @product }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    authorize @product
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to @product, notice: "Produit #{@product.name} mis à jour avec succès.", status: :see_other }
        format.json { render :show, status: :ok, location: @product }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    authorize @product
    @product.destroy!
    respond_to do |format|
      format.html { redirect_to products_path, notice: "Produit #{@product.name} effacé avec succès.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_product
    # CORRECTION : On cherche le produit AVANT de l'autoriser
    @product = Product.find(params.expect(:id))
    authorize @product
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :minimum_stock, :current_stock).merge(user: current_user)
  end
  def set_product
  @product = Product.find(params[:id]) # On trouve le produit d'abord
  authorize @product                   # On vérifie les permissions ensuite
end
end