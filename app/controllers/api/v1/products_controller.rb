module Api
  module V1
class ProductsController < ApplicationController
  def index
    @products = Product.active.includes(images_attachments: :blob, stocks: [])
    @products = @products.featured if params[:featured].present?
    @products = @products.by_category(params[:category_id]) if params[:category_id].present?
    @products = @products.by_type(params[:product_type]) if params[:product_type].present?
    
    render json: @products.map { |product| product_json(product) }
  end

  def show
    @product = Product.active.includes(images_attachments: :blob, stocks: []).find(params[:id])
    render json: product_json(@product)
  end

  private

  def product_json(product)
    {
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price,
      sku: product.sku,
      is_featured: product.is_featured,
      category_id: product.category_id,
      images: product.images.attached? ? product.images.map { |image| rails_blob_url(image) } : [],
      total_quantity: product.total_quantity,
      in_stock: product.in_stock?,
      available_colors: product.available_colors,
      available_sizes: product.available_sizes,
      available_materials: product.available_materials,
      stocks: product.stocks.map do |stock|
        {
          id: stock.id,
          sku: stock.sku,
          color: stock.color,
          size: stock.size,
          material: stock.material,
          quantity: stock.quantity,
          price_adjustment: stock.price_adjustment,
          final_price: product.price + stock.price_adjustment
        }
      end,
      created_at: product.created_at,
      updated_at: product.updated_at
    }
  end
end
end
end