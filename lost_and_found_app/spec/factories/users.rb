FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "factory-user#{n}@example.com" }
    name { "Factory #{email}" }
    password { "ABCabc123!@#" }
    trait :general do
      role { :general }
      facility_id { nil }
    end 
    trait :staff do
      role { :staff }
      association :facility
    end
    trait :admin do
      role { :admin }
      facility_id { nil }
    end
  end
end