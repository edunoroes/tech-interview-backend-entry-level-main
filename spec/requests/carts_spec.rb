require 'rails_helper'

RSpec.describe "/carts", type: :request do
  let(:cart) { create(:cart) }
  let(:product) { create(:product, name: "Test Product", price: 10.0) }

  describe "GET /cart" do
    context "when cart is empty" do
      it "returns empty cart" do
        get '/cart'
        
        expect(response).to have_http_status(:success)
        json_response = JSON.parse(response.body)
        expect(json_response['products']).to be_empty
        expect(json_response['total_price']).to eq(0.0)
      end
    end

    context "when cart has products" do
      before do
        allow_any_instance_of(CartsController).to receive(:current_cart).and_return(cart)
        create(:cart_product, cart: cart, product: product, quantity: 2)
        cart.calculate_total_price!
      end

      it "returns cart with products" do
        get '/cart'
        
        expect(response).to have_http_status(:success)
        json_response = JSON.parse(response.body)
        expect(json_response['products'].length).to eq(1)
        expect(json_response['products'][0]['name']).to eq('Test Product')
        expect(json_response['products'][0]['quantity']).to eq(2)
        expect(json_response['total_price']).to eq("20.0")
      end
    end
  end

  describe "POST /cart" do
    context "when adding a new product" do
      it "creates a new cart product" do
        expect {
          post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
        }.to change(CartProduct, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['products'][0]['quantity']).to eq(2)
      end
    end

    context "when adding an existing product" do
      before do
        allow_any_instance_of(CartsController).to receive(:current_cart).and_return(cart)
        create(:cart_product, cart: cart, product: product, quantity: 1)
      end

      it "updates the quantity of existing cart product" do
        expect {
          post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
        }.not_to change(CartProduct, :count)

        json_response = JSON.parse(response.body)
        expect(json_response['products'][0]['quantity']).to eq(3)
      end
    end

    context "when product does not exist" do
      it "returns not found error" do
        post '/cart', params: { product_id: 999, quantity: 1 }, as: :json
        
        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Product not found')
      end
    end
  end

  describe "POST /cart/add_item" do
    let!(:cart_product) { create(:cart_product, cart: cart, product: product, quantity: 1) }

    before do
      allow_any_instance_of(CartsController).to receive(:current_cart).and_return(cart)
    end

    context 'when the product already is in the cart' do
      it 'updates the quantity of the existing item in the cart' do
        post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
        
        expect(response).to have_http_status(:success)
        expect(cart_product.reload.quantity).to eq(2)
        
        json_response = JSON.parse(response.body)
        expect(json_response['products'][0]['quantity']).to eq(2)
      end
    end

    context 'when the product is not in the cart' do
      let(:new_product) { create(:product, name: "New Product", price: 5.0) }

      it 'adds the product to the cart' do
        expect {
          post '/cart/add_item', params: { product_id: new_product.id, quantity: 2 }, as: :json
        }.to change(CartProduct, :count).by(1)

        expect(response).to have_http_status(:success)
        json_response = JSON.parse(response.body)
        expect(json_response['products'].length).to eq(2)
      end
    end
  end

  describe "DELETE /cart/:product_id" do
    let!(:cart_product) { create(:cart_product, cart: cart, product: product, quantity: 2) }

    before do
      allow_any_instance_of(CartsController).to receive(:current_cart).and_return(cart)
    end

    context "when product exists in cart" do
      it "removes the product from cart" do
        expect {
          delete "/cart/#{product.id}"
        }.to change(CartProduct, :count).by(-1)

        expect(response).to have_http_status(:success)
        json_response = JSON.parse(response.body)
        expect(json_response['products']).to be_empty
      end
    end

    context "when product does not exist in cart" do
      let(:other_product) { create(:product) }

      it "returns not found error" do
        delete "/cart/#{other_product.id}"
        
        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Product not found in cart')
      end
    end
  end
end
