FactoryBot.define do
  factory :cart do
    total_price { 0.0 }
    abandoned { false }
    last_interaction_at { Time.current }

    factory :shopping_cart do
      total_price { 10.0 }
    end
  end
end