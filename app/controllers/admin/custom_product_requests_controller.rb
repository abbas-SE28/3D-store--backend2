module Admin
  class CustomProductRequestsController < ApplicationController
    include Authentication
    before_action :authenticate_token
    before_action :require_admin
    before_action :set_request, only: [:show, :update, :destroy, :set_price, :approve, :reject]

    def index
      @requests = CustomProductRequest.all
      @requests = @requests.where(status: params[:status]) if params[:status].present?
      
      render json: @requests.map { |request| request_with_details(request) }
    end

    def show
      render json: request_with_details(@request)
    end

    def create
      @request = CustomProductRequest.new(admin_request_params)
      @request.user = Current.user if Current.user

      if @request.save
        render json: {
          message: "Custom product request created successfully",
          request: request_with_details(@request)
        }, status: :created
      else
        render json: { 
          error: { 
            message: "Validation failed", 
            details: @request.errors 
          } 
        }, status: :unprocessable_entity
      end
    end

    def update
      if @request.update(admin_request_params)
        render json: request_with_details(@request)
      else
        render json: { error: { message: "Validation failed", details: @request.errors } }, status: :unprocessable_entity
      end
    end

    def set_price
      price = params[:price].to_f
      admin_notes = params[:admin_notes]

      if price <= 0
        render json: { error: { message: "Price must be greater than 0" } }, status: :unprocessable_entity
        return
      end

      if @request.set_price!(price)
        # Update admin notes if provided
        @request.update(admin_notes: admin_notes) if admin_notes.present?
        
        render json: {
          message: "Price set successfully. Customer will be notified.",
          request: request_with_details(@request)
        }
      else
        render json: { 
          error: { 
            message: "Cannot set price for this request", 
            details: @request.errors 
          }
        }, status: :unprocessable_entity
      end
    end

    def approve
      if @request.approve!
        render json: {
          message: "Request approved successfully.",
          request: request_with_details(@request)
        }
      else
        render json: { 
          error: { 
            message: "Cannot approve request", 
            details: @request.errors 
          }
        }, status: :unprocessable_entity
      end
    end

    def reject
      if @request.reject!
        render json: {
          message: "Request rejected successfully.",
          request: request_with_details(@request)
        }
      else
        render json: { 
          error: { 
            message: "Cannot reject request", 
            details: @request.errors 
          }
        }, status: :unprocessable_entity
      end
    end

    def destroy
      @request.destroy
      head :no_content
    end

    private

    def set_request
      @request = CustomProductRequest.find(params[:id])
    end

    def admin_request_params
      params.require(:custom_product_request).permit(
        :name,
        :description,
        :admin_notes,
        :contact_phone,
        specifications: {},
        reference_images: []
      )
    end

    def request_with_details(request)
      {
        id: request.id,
        name: request.name,
        description: request.description,
        specifications: request.specifications,
        reference_images: request.reference_image_urls,
        status: request.status,
        estimated_price: request.estimated_price,
        admin_notes: request.admin_notes,
        contact_info: request.contact_info,
        contact_phone: request.contact_phone,
        user_id: request.user_id,
        created_at: request.created_at,
        updated_at: request.updated_at
      }
    end
  end
end 