module Api
  module V1
    class CategoriesController < ApplicationController
    allow_unauthenticated_access
    
    def index
      @categories = Category.active.includes(image_attachment: :blob)
      render json: @categories.map { |category| category_json(category) }
    end
  
    def show
      @category = Category.active.includes(image_attachment: :blob).find(params[:id])
      render json: category_json(@category)
    rescue ActiveRecord::RecordNotFound
      render json: { error: { message: "Category not found" } }, status: :not_found
    end

    private

    def category_json(category)
      {
        id: category.id,
        name: category.name,
        description: category.description,
        image: category.image.attached? ? rails_blob_url(category.image) : nil,
        created_at: category.created_at,
        updated_at: category.updated_at
      }
    end
  end 
end
end