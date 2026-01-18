class Student < ApplicationRecord
  has_many :race_participants, dependent: :destroy
  has_many :races, through: :race_participants

  validates :name, presence: true, uniqueness: true

  def self.available_for_race(race)
    return Student.all if race.new_record?

    where.not(id: race.students.pluck(:id))
  end
end
