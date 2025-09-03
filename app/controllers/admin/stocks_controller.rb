module Admin
  class StocksController < ApplicationController
    include Authentication
    before_action :require_authentication
    before_action :require_admin
    before_action :set_product
    before_action :set_stock, only: [:show, :update, :destroy]

    def index
      @stocks = @product.stocks.includes(:product)
      render json: @stocks.map { |stock| stock_json(stock) }
    end

    def show
      render json: stock_json(@stock)
    end

    def create
      @stock = @product.stocks.build(stock_params)
      
      if @stock.save
        render json: stock_json(@stock), status: :created
      else
        render json: { 
          error: { 
            message: "Validation failed", 
            details: @stock.errors 
          } 
        }, status: :unprocessable_entity
      end
    end

    def update
      if @stock.update(stock_params)
        render json: stock_json(@stock)
      else
        render json: { 
          error: { 
            message: "Validation failed", 
            details: @stock.errors 
          } 
        }, status: :unprocessable_entity
      end
    end

    def destroy
      @stock.destroy!
      head :no_content
    end

    private

    def set_product
      @product = Product.find(params[:product_id])
    end

    def set_stock
      @stock = @product.stocks.find(params[:id])
    end

    def stock_params
      params.require(:stock).permit(
        :color, :size, :material, :quantity, :price_adjustment
      )
    end
    
    def stock_json(stock)
      {
        id: stock.id,
        product_id: stock.product_id,
        sku: stock.sku,
        color: stock.color,
        size: stock.size,
        material: stock.material,
        quantity: stock.quantity,
        price_adjustment: stock.price_adjustment,
        final_price: stock.final_price,
        stock_name: stock.stock_name,
        in_stock: stock.in_stock?,
        created_at: stock.created_at,
        updated_at: stock.updated_at
      }
    end
  end
end 