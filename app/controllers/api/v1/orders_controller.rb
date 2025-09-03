module Api
  module V1
class OrdersController < ApplicationController
  before_action :set_order, only: [:show]
  before_action :require_authentication, only: [:index, :show]
  allow_unauthenticated_access only: [:create]

  def index
    @orders = Current.user.orders.order(created_at: :desc)
    render json: @orders, include: :order_items
  end

  def show
    @order = Current.user.orders.find(params[:id])
    render json: @order, include: :order_items
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Order not found" }, status: :not_found
  end

  def create
    authenticate_token
    @order = Order.new(order_params)
    @order.user = Current.user if authenticated?

    if @order.save
      render json: @order, status: :created
    else
      render json: { error: { message: "Validation failed", details: @order.errors } }, status: :unprocessable_entity
    end
  end

  private

  def order_params
    params.require(:order).permit(
      :customer_name,
      :customer_phone,
      :delivery_address,
      :payment_method,
      order_items_attributes: [
        :product_id,
        :custom_product_request_id,
        :quantity,
        :selected_color,
        :selected_size,
        :selected_material
      ]
    )
  end
end
end
end