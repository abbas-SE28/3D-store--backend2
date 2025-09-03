module Admin
    class CategoriesController < ApplicationController
      before_action :set_category, only: [:show, :update, :destroy, :toggle_status]
  
      def index
        @categories = Category.includes(image_attachment: :blob).all
        render json: @categories.map { |category| category_json(category) }
      end
  
      def show
        render json: category_json(@category)
      end
  
      def create
        @category = Category.new(category_params)
  
        if @category.save
          render json: category_json(@category), status: :created
        else
          render json: { error: { message: "Validation failed", details: @category.errors } }, status: :unprocessable_entity
        end
      end
  
      def update
        if @category.update(category_params)
          render json: category_json(@category)
        else
          render json: { error: { message: "Validation failed", details: @category.errors } }, status: :unprocessable_entity
        end
      end
  
      def destroy
        if @category.destroy
          head :no_content
        else
          render json: { error: { message: "Could not delete category" } }, status: :unprocessable_entity
        end
      end
  
      def toggle_status
        if @category.toggle_status!
          render json: category_json(@category)
        else
          render json: { error: { message: "Could not toggle status" } }, status: :unprocessable_entity
        end
      end
  
      private
  
      def set_category
        @category = Category.includes(image_attachment: :blob).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: { message: "Category not found" } }, status: :not_found
      end

      def category_json(category)
        {
          id: category.id,
          name: category.name,
          description: category.description,
          is_active: category.is_active,
          image: category.image.attached? ? rails_blob_url(category.image) : nil,
          created_at: category.created_at,
          updated_at: category.updated_at
        }
      end
  
      def category_params
        params.require(:category).permit(:name, :description, :is_active, :image)
      end
    end
  end 