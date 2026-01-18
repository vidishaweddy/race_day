class Race < ApplicationRecord
  has_many :race_participants, dependent: :destroy
  has_many :students, through: :race_participants

  validates :name, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending completed] }
  validate :must_have_at_least_two_participants, on: :create
  validate :validate_final_places_sequence
  validate :validate_no_duplicate_lanes
  validate :validate_no_duplicate_students
  validates_associated :race_participants

  accepts_nested_attributes_for :race_participants, allow_destroy: true, reject_if: :all_blank

  def completed?
    status == "completed"
  end

  def pending?
    status == "pending"
  end

  def results_entered?
    race_participants.all? { |rp| rp.final_place.present? }
  end

  def mark_as_completed!
    update!(status: "completed")
  end

  def sorted_participants
    race_participants.order(:final_place)
  end

  def results_by_place
    race_participants.where.not(final_place: nil).order(:final_place)
  end

  private

  def must_have_at_least_two_participants
    return unless race_participants.reject(&:marked_for_destruction?).size < 2

    errors.add(:base, I18n.t('activerecord.errors.models.race.attributes.base.minimum_participants'))
  end

  def validate_final_places_sequence
    all_places = race_participants.reject(&:marked_for_destruction?)
                                  .map(&:final_place)
                                  .compact
                                  .sort

    return if all_places.empty?

    expected_places = []
    current_place = 1

    all_places.each_with_index do |place, idx|
      if idx.zero? || place != all_places[idx - 1]
        current_place = idx + 1
      end
      expected_places << current_place
    end

    unless all_places == expected_places
      errors.add(:base, I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence'))
    end
  end

  def validate_no_duplicate_lanes
    lanes = race_participants.reject(&:marked_for_destruction?).map(&:lane).compact
    duplicates = lanes.select { |lane| lanes.count(lane) > 1 }.uniq
    
    if duplicates.any?
      errors.add(:base, I18n.t('activerecord.errors.models.race.attributes.base.duplicate_lane'))
    end
  end

  def validate_no_duplicate_students
    student_ids = race_participants.reject(&:marked_for_destruction?).map(&:student_id).compact
    duplicates = student_ids.select { |id| student_ids.count(id) > 1 }.uniq
    
    if duplicates.any?
      errors.add(:base, I18n.t('activerecord.errors.models.race.attributes.base.duplicate_student'))
    end
  end
end
