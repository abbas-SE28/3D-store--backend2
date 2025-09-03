module Api
  module V1
    class CustomProductRequestsController < ApplicationController
      include Authentication
      allow_unauthenticated_access only: [:create]

      def create
        # First authenticate the token if present
        authenticate_token
        
        @request = CustomProductRequest.new(custom_product_request_params)
        
        if authenticated?
          @request.user = Current.user
        end
        
        if @request.save
          render json: {
            message: "Thank you for your custom product request. Our team will contact you soon to discuss the details.",
            request_id: @request.id,
            name: @request.name,
            description: @request.description,
            specifications: @request.specifications,
            reference_images: @request.reference_image_urls
          }, status: :created
        else
          render json: { error: { message: "Validation failed", details: @request.errors } }, status: :unprocessable_entity
        end
      end

      def show
        @request = CustomProductRequest.find(params[:id])
        authorize! @request # Ensure user can only see their own requests
        
        render json: {
          request_id: @request.id,
          name: @request.name,
          description: @request.description,
          specifications: @request.specifications,
          reference_images: @request.reference_image_urls,
          created_at: @request.created_at
        }
      end

      private

      def custom_product_request_params
        params.require(:custom_product_request).permit(
          :name,
          :description,
          :contact_email,    # Added contact email
          :contact_phone,    # Added contact phone
          specifications: {},
          reference_images: []  # Now accepts file uploads
        )
      end
    end 
  end
end