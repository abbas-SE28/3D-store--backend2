module Admin
  class ProductsController < ApplicationController
    include Authentication
    before_action :require_authentication
    before_action :require_admin
    before_action :set_product, only: [:show, :update, :destroy, :toggle_status, :toggle_featured]

    def index
      @products = Product.includes(images_attachments: :blob).all
      render json: @products.map { |product| product_json(product) }
    end

    def show
      render json: product_json(@product)
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        render json: product_json(@product), status: :created
      else
        render json: { error: { message: "Validation failed", details: @product.errors } }, status: :unprocessable_entity
      end
    end

    def update
      if @product.update(product_params)
        render json: product_json(@product)
      else
        render json: { error: { message: "Validation failed", details: @product.errors } }, status: :unprocessable_entity
      end
    end

    def destroy
      begin
        @product.destroy!
        head :no_content
      rescue ActiveRecord::DeleteRestrictionError => e
        render json: { 
          error: { 
            message: "Cannot delete product", 
            details: "Product has associated orders and cannot be deleted" 
          } 
        }, status: :unprocessable_entity
      rescue => e
        render json: { 
          error: { 
            message: "Failed to delete product", 
            details: e.message 
          } 
        }, status: :internal_server_error
      end
    end

    def toggle_status
      @product.toggle_status!
      render json: product_json(@product)
    end

    def toggle_featured
      @product.toggle_featured!
      render json: product_json(@product)
    end

    private

    def set_product
      @product = Product.includes(images_attachments: :blob).find(params[:id])
    end

    def product_json(product)
      {
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        sku: product.sku,
        is_active: product.is_active,
        is_featured: product.is_featured,
        category_id: product.category_id,
        custom_product_request_id: product.custom_product_request_id,
        images: product.images.attached? ? product.images.map { |image| rails_blob_url(image) } : [],
        created_at: product.created_at,
        updated_at: product.updated_at
      }
    end

    def product_params
      params.require(:product).permit(
        :category_id,
        :name,
        :description,
        :price,
        :is_active,
        :is_featured,
        images: []
      )
    end
  end
end 