FactoryBot.define do
  factory :race_participant do
    race
    student
    sequence(:lane) { |n| n }
    final_place { nil }

    trait :with_result do
      sequence(:final_place) { |n| n }
    end
  end
end
