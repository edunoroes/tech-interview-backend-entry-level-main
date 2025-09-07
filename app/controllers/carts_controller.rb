class CartsController < ApplicationController
  before_action :set_cart, only: [:show]
  before_action :set_product, only: [:create, :add_item, :remove_product]
  before_action :validate_quantity, only: [:create, :add_item]

  def show
    render json: cart_json(@cart)
  end

  def create
    @cart = current_cart
    
    cart_product = @cart.cart_products.find_by(product: @product)
    
    if cart_product
      cart_product.quantity += params[:quantity].to_i
      cart_product.save!
    else
      @cart.cart_products.create!(product: @product, quantity: params[:quantity].to_i)
    end
    
    @cart.update_last_interaction
    @cart.calculate_total_price!
    
    render json: cart_json(@cart), status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def add_item
    @cart = current_cart
    cart_product = @cart.cart_products.find_by(product: @product)
    
    if cart_product
      cart_product.quantity += params[:quantity].to_i
      cart_product.save!
    else
      @cart.cart_products.create!(product: @product, quantity: params[:quantity].to_i)
    end
    
    @cart.update_last_interaction
    @cart.calculate_total_price!
    
    render json: cart_json(@cart)
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def remove_product
    @cart = current_cart
    cart_product = @cart.cart_products.find_by(product: @product)
    
    unless cart_product
      return render json: { error: 'Product not found in cart' }, status: :not_found
    end
    
    cart_product.destroy!
    @cart.update_last_interaction
    @cart.calculate_total_price!
    
    render json: cart_json(@cart)
  end

  private

  def set_cart
    @cart = current_cart
  end


  def set_product
    return render json: { error: 'Product ID is required' }, status: :unprocessable_entity unless params[:product_id].present?
    
    @product = Product.find(params[:product_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Product not found' }, status: :not_found
  end

  def current_cart
    cart_id = session[:cart_id]
    
    if cart_id
      cart = Cart.find_by(id: cart_id)
      return cart if cart && !cart.abandoned?
    end
    
    cart = Cart.create!
    session[:cart_id] = cart.id
    cart
  end

  def cart_json(cart)
    {
      id: cart.id,
      products: cart.cart_products.includes(:product).map do |cp|
        {
          id: cp.product.id,
          name: cp.product.name,
          quantity: cp.quantity,
          unit_price: cp.product.price,
          total_price: cp.total_price
        }
      end,
      total_price: cart.total_price
    }
  end

  def cart_params
    params.permit(:product_id, :quantity)
  end

  def validate_quantity
    return render json: { error: 'Quantity must be greater than 0' }, status: :unprocessable_entity unless params[:quantity].to_i > 0
  end
end
