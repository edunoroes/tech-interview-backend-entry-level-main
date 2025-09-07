class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform
    mark_abandoned_carts
    remove_old_abandoned_carts
  end

  private

  def mark_abandoned_carts
    Cart.where(abandoned: false)
        .where('last_interaction_at <= ?', 3.hours.ago)
        .find_each do |cart|
      cart.mark_as_abandoned
      Rails.logger.info "Cart #{cart.id} marked as abandoned"
    end
  end

  def remove_old_abandoned_carts
    Cart.where(abandoned: true)
        .where('abandoned_at <= ?', 7.days.ago)
        .find_each do |cart|
      Rails.logger.info "Removing abandoned cart #{cart.id}"
      cart.destroy!
    end
  end
end
