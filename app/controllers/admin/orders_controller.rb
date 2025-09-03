module Admin
  class OrdersController < ApplicationController
    include Authentication
    before_action :require_admin
    before_action :set_order, except: [:index, :create]

    def index
      @orders = Order.all
      @orders = @orders.where(status: params[:status]) if params[:status].present?
      @orders = @orders.where(fulfillment_status: params[:fulfillment_status]) if params[:fulfillment_status].present?
      @orders = @orders.by_customer_phone(params[:customer_phone]) if params[:customer_phone].present?
      @orders = @orders.order(created_at: :desc)

      render json: @orders
    end

    def show
      render json: @order, include: { order_items: { include: :product } }
    end

    def create
      @order = Order.new(create_order_params)
      
      if @order.save
        render json: @order, include: :order_items, status: :created
      else
        render json: { 
          error: { 
            message: "Failed to create order", 
            details: @order.errors 
          } 
        }, status: :unprocessable_entity
      end
    end

    def update
      if @order.update(admin_order_params)
        render json: @order
      else
        render json: { error: { message: "Validation failed", details: @order.errors } }, status: :unprocessable_entity
      end
    end

    def confirm
      if @order.confirm!
        render json: @order
      else
        render json: { error: { message: "Cannot confirm order", details: @order.errors } }, status: :unprocessable_entity
      end
    end

    def fulfill
      if @order.fulfill!
        render json: @order
      else
        render json: { error: { message: "Cannot fulfill order", details: @order.errors } }, status: :unprocessable_entity
      end
    end

    def cancel
      if @order.cancel!
        render json: @order
      else
        render json: { error: { message: "Cannot cancel order", details: @order.errors } }, status: :unprocessable_entity
      end
    end

    def unfulfill
      if @order.unfulfill!
        render json: @order
      else
        render json: { error: { message: "Cannot unfulfill order", details: @order.errors } }, status: :unprocessable_entity
      end
    end

    def destroy
      @order.destroy
      head :no_content
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end

    def admin_order_params
      params.require(:order).permit(
        :customer_name,
        :customer_phone, 
        :delivery_address, 
        :notes,
        order_items_attributes: [:id, :product_id, :quantity, :unit_price, :_destroy]
      )
    end

    def create_order_params
      params.require(:order).permit(
        :customer_name, 
        :customer_phone, 
        :delivery_address, 
        :notes,
        order_items_attributes: [:product_id, :quantity, :unit_price]
      )
    end

    def require_admin
      unless Current.user&.admin?
        render json: { error: "Unauthorized. Admin access required." }, status: :forbidden
      end
    end
  end
end 