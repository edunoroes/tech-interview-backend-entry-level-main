class Cart < ApplicationRecord
  has_many :cart_products, dependent: :destroy
  has_many :products, through: :cart_products

  validates_numericality_of :total_price, greater_than_or_equal_to: 0, allow_nil: true

  after_initialize :set_default_total_price, if: :new_record?

  def mark_as_abandoned
    update!(abandoned: true, abandoned_at: Time.current)
  end

  def abandoned?
    abandoned
  end

  def remove_if_abandoned
    return unless abandoned? && abandoned_at.present? && abandoned_at <= 7.days.ago
    destroy
  end

  def inactive_for?(time)
    return false unless last_interaction_at

    last_interaction_at <= time.ago
  end

  def update_last_interaction
    update!(last_interaction_at: Time.current)
  end

  def calculate_total_price!
    update!(total_price: cart_products.sum(&:total_price))
  end

  private

  def set_default_total_price
    self.total_price ||= 0.0
  end
end
