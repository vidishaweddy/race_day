FactoryBot.define do
  factory :race do
    sequence(:name) { |n| "Race #{n}" }
    status { "pending" }
    race_date { 1.day.from_now }

    # Default factory creates with minimal participants to pass validation
    after(:build) do |race|
      if race.race_participants.empty?
        2.times do |i|
          student = create(:student)
          race.race_participants.build(student: student, lane: i + 1)
        end
      end
    end

    trait :with_participants do
      transient do
        participants_count { 4 }
      end

      after(:build) do |race, evaluator|
        race.race_participants.clear
        evaluator.participants_count.times do |i|
          student = create(:student)
          race.race_participants.build(student: student, lane: i + 1)
        end
      end
    end

    trait :completed do
      status { "completed" }
    end
  end
end
