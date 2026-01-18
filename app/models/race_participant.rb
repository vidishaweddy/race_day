class RaceParticipant < ApplicationRecord
  belongs_to :race
  belongs_to :student

  validates :lane, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :lane, uniqueness: { scope: :race_id, message: "is already assigned to another student" }
  validates :student_id, uniqueness: { scope: :race_id, message: "is already in this race" }
  validates :final_place, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  scope :ordered_by_lane, -> { order(:lane) }
  scope :ordered_by_place, -> { order(:final_place) }
  scope :with_results, -> { where.not(final_place: nil) }
end
