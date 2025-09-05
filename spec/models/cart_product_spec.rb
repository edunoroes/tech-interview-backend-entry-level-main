require 'rails_helper'

RSpec.describe CartProduct, type: :model do
  describe 'associations' do
    it { should belong_to(:cart) }
    it { should belong_to(:product) }
  end

  describe 'validations' do
    subject { build(:cart_product) }

    it { should validate_presence_of(:quantity) }
    it { should validate_numericality_of(:quantity).is_greater_than(0) }
    it { should validate_uniqueness_of(:cart_id).scoped_to(:product_id) }
  end

  describe '#total_price' do
    it 'calculates the total price correctly' do
      product = create(:product, price: 10.0)
      cart_product = create(:cart_product, product: product, quantity: 3)

      expect(cart_product.total_price).to eq(30.0)
    end
  end
end