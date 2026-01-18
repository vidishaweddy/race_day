class RaceResultsValidator
  attr_reader :race, :errors

  def initialize(race)
    @race = race
    @errors = []
  end

  def validate
    @errors = []
    validate_final_places_sequence
    errors.empty?
  end

  private

  def validate_final_places_sequence
    all_places = race.race_participants
                     .reject(&:marked_for_destruction?)
                     .map(&:final_place)
                     .compact
                     .sort

    return if all_places.empty?

    expected_places = calculate_expected_places(all_places)

    unless all_places == expected_places
      @errors << I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence')
    end
  end

  def calculate_expected_places(sorted_places)
    expected = []
    current_place = 1

    sorted_places.each_with_index do |place, index|
      if index.zero? || place != sorted_places[index - 1]
        current_place = index + 1
      end
      expected << current_place
    end

    expected
  end
end
