require 'rails_helper'

RSpec.describe MarkCartAsAbandonedJob, type: :job do
  describe '#perform' do
    let!(:active_cart) { create(:cart, last_interaction_at: 1.hour.ago) }
    let!(:inactive_cart) { create(:cart, last_interaction_at: 4.hours.ago) }
    let!(:abandoned_cart_recent) { create(:cart, abandoned: true, abandoned_at: 1.day.ago) }
    let!(:abandoned_cart_old) { create(:cart, abandoned: true, abandoned_at: 8.days.ago) }

    it 'marks inactive carts as abandoned' do
      expect { described_class.new.perform }
        .to change { inactive_cart.reload.abandoned? }
        .from(false).to(true)
    end

    it 'does not mark active carts as abandoned' do
      expect { described_class.new.perform }
        .not_to change { active_cart.reload.abandoned? }
    end

    it 'removes old abandoned carts' do
      expect { described_class.new.perform }
        .to change { Cart.exists?(abandoned_cart_old.id) }
        .from(true).to(false)
    end

    it 'does not remove recent abandoned carts' do
      expect { described_class.new.perform }
        .not_to change { Cart.exists?(abandoned_cart_recent.id) }
    end

    it 'sets abandoned_at when marking cart as abandoned' do
      described_class.new.perform
      expect(inactive_cart.reload.abandoned_at).to be_present
    end
  end
end
