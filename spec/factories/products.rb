FactoryBot.define do
  factory :product do
    name { "Test Product" }
    price { 10.50 }

    trait :expensive do
      price { 100.0 }
    end

    trait :cheap do
      price { 1.0 }
    end
  end
end