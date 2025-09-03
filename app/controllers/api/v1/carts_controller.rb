module Api
  module V1
class CartsController < ApplicationController
  include ActionController::Caching
  include RateLimiter

  before_action :set_cart, except: [:create]
  before_action :authenticate_token, only: [:attach_user]
  before_action :require_authentication, only: [:attach_user]

  # Rate limit: 100 requests per 15 minutes
  rate_limit threshold: 100, interval: 15.minutes

  # GET /cart/:cart_id
  def show
    cart_data = Rails.cache.fetch("cart/#{@cart.cart_id}", expires_in: 30.seconds) do
      {
        cart_id: @cart.cart_id,
        items: @cart.cart_items.includes(:product).map do |item|
          {
            id: item.id,
            product_id: item.product_id,
            product_name: item.product.name,
            quantity: item.quantity,
            unit_price: item.unit_price,
            total_price: item.total_price,
            selected_color: item.selected_color,
            selected_size: item.selected_size,
            selected_material: item.selected_material
          }
        end,
        total_amount: @cart.total_amount,
        status: @cart.status
      }
    end

    render json: cart_data
  end

  # POST /cart
  def create
    @cart = Cart.new
    @cart.user = Current.user if authenticated?

    if @cart.save
      render json: {
        message: "Cart created successfully",
        cart: {
          cart_id: @cart.cart_id,
          status: @cart.status,
          total_amount: @cart.total_amount,
          items_count: @cart.cart_items.count,
          items: []
        }
      }, status: :created
    else
      render json: { error: { message: "Failed to create cart", details: @cart.errors } }, status: :unprocessable_entity
    end
  end

  # POST /cart/:cart_id/items
  def add_item
    unless @cart.active?
      return render json: { 
        error: { 
          message: "Cart is no longer active", 
          details: { status: @cart.status, reason: "Cart has been converted to an order" } 
        } 
      }, status: :unprocessable_entity
    end

    @item = @cart.cart_items.build(cart_item_params)

    if @item.save
      Rails.cache.delete("cart/#{@cart.cart_id}")
      render json: @item, status: :created
    else
      render json: { error: { message: "Failed to add item", details: @item.errors } }, status: :unprocessable_entity
    end
  end

  # PATCH /cart/:cart_id/items/:id
  def update_item
    unless @cart.active?
      return render json: { 
        error: { 
          message: "Cart is no longer active", 
          details: { status: @cart.status, reason: "Cart has been converted to an order" } 
        } 
      }, status: :unprocessable_entity
    end

    @item = @cart.cart_items.find(params[:id])

    if @item.update(cart_item_params)
      Rails.cache.delete("cart/#{@cart.cart_id}")
      render json: @item
    else
      render json: { error: { message: "Failed to update item", details: @item.errors } }, status: :unprocessable_entity
    end
  end

  # DELETE /cart/:cart_id/items/:id
  def remove_item
    unless @cart.active?
      return render json: { 
        error: { 
          message: "Cart is no longer active", 
          details: { status: @cart.status, reason: "Cart has been converted to an order" } 
        } 
      }, status: :unprocessable_entity
    end

    @item = @cart.cart_items.find(params[:id])
    @item.destroy

    Rails.cache.delete("cart/#{@cart.cart_id}")
    head :no_content
  end

  # PATCH /cart/:cart_id/attach_user
  def attach_user
    return head :not_found unless @cart.active?
    return head :forbidden if @cart.user.present?

    existing_user_cart = Current.user.carts.active.first

    if existing_user_cart
      if existing_user_cart.merge_with(@cart)
        render json: { cart_id: existing_user_cart.cart_id }
      else
        render json: { error: "Failed to merge carts" }, status: :unprocessable_entity
      end
    else
      if @cart.update(user: Current.user)
        render json: { cart_id: @cart.cart_id }
      else
        render json: { error: "Failed to attach user" }, status: :unprocessable_entity
      end
    end
  end

  # POST /cart/:cart_id/checkout
  def checkout
    return head :not_found unless @cart.active?
    return render json: { error: { message: "Cart is empty" } }, status: :unprocessable_entity if @cart.cart_items.empty?

    ActiveRecord::Base.transaction do
      # Create order from cart
      @order = Order.new(checkout_params)
      @order.user = Current.user if authenticated?
      @order.total_amount = @cart.total_amount

      # Create order items from cart items
      @cart.cart_items.each do |cart_item|
        @order.order_items.build(
          product: cart_item.product,
          quantity: cart_item.quantity,
          unit_price: cart_item.unit_price,
          selected_color: cart_item.selected_color,
          selected_size: cart_item.selected_size,
          selected_material: cart_item.selected_material
        )
      end

      if @order.save
        # Mark cart as converted
        @cart.update!(status: 'converted')
        
        Rails.cache.delete("cart/#{@cart.cart_id}")
        
        render json: {
          message: "Order created successfully",
          order: {
            order_number: @order.order_number,
            total_amount: @order.total_amount,
            status: @order.status,
            customer_name: @order.customer_name
          }
        }, status: :created
      else
        render json: { error: { message: "Failed to create order", details: @order.errors } }, status: :unprocessable_entity
      end
    end
  rescue => e
    render json: { error: { message: "Checkout failed: #{e.message}" } }, status: :internal_server_error
  end

  private

  def set_cart
    @cart = Cart.find_by!(cart_id: params[:cart_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Cart not found" }, status: :not_found
  end

  def cart_item_params
    params.require(:cart_item).permit(
      :product_id,
      :quantity,
      :selected_color,
      :selected_size,
      :selected_material
    )
  end

  def checkout_params
    params.permit(
      :customer_name,
      :customer_phone,
      :delivery_address,
      :payment_method,
      :notes
    )
  end
end   
end
end
