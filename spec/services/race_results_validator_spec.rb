require 'rails_helper'

RSpec.describe RaceResultsValidator, type: :service do
  let(:race) { create(:race, :with_participants, participants_count: 4) }
  let(:validator) { described_class.new(race) }

  describe '#validate' do
    context 'with valid sequential places' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 2
        race.race_participants[2].final_place = 3
        race.race_participants[3].final_place = 4
      end

      it 'returns true' do
        expect(validator.validate).to be true
      end

      it 'has no errors' do
        validator.validate
        expect(validator.errors).to be_empty
      end
    end

    context 'with valid ties' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 1
        race.race_participants[2].final_place = 3
        race.race_participants[3].final_place = 4
      end

      it 'returns true for two-way tie' do
        expect(validator.validate).to be true
      end

      it 'has no errors' do
        validator.validate
        expect(validator.errors).to be_empty
      end
    end

    context 'with three-way tie' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 1
        race.race_participants[2].final_place = 1
        race.race_participants[3].final_place = 4
      end

      it 'returns true' do
        expect(validator.validate).to be true
      end

      it 'has no errors' do
        validator.validate
        expect(validator.errors).to be_empty
      end
    end

    context 'with ties in middle positions' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 2
        race.race_participants[2].final_place = 2
        race.race_participants[3].final_place = 4
      end

      it 'returns true' do
        expect(validator.validate).to be true
      end
    end

    context 'with gaps in places' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 2
        race.race_participants[2].final_place = 4  # Gap - skips 3
        race.race_participants[3].final_place = 5
      end

      it 'returns false' do
        expect(validator.validate).to be false
      end

      it 'has error message' do
        validator.validate
        expect(validator.errors).to include(I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence'))
      end
    end

    context 'with invalid tie sequence (missing place)' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 1
        race.race_participants[2].final_place = 2  # Should be 3 after two 1st places
        race.race_participants[3].final_place = 3
      end

      it 'returns false' do
        expect(validator.validate).to be false
      end

      it 'has error message' do
        validator.validate
        expect(validator.errors).to include(I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence'))
      end
    end

    context 'with no final places set' do
      before do
        race.race_participants.each { |rp| rp.final_place = nil }
      end

      it 'returns true when all places are nil' do
        expect(validator.validate).to be true
      end

      it 'has no errors' do
        validator.validate
        expect(validator.errors).to be_empty
      end
    end

    context 'with some nil final places' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 2
        race.race_participants[2].final_place = nil
        race.race_participants[3].final_place = nil
      end

      it 'returns true and ignores nil values' do
        expect(validator.validate).to be true
      end
    end

    context 'with marked for destruction participants' do
      before do
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 3  # This would be a gap...
        race.race_participants[2].final_place = 2
        race.race_participants[3].final_place = 4
        
        # But if participant with place 2 is marked for destruction, 1,3,4 is invalid
        race.race_participants[2].mark_for_destruction
      end

      it 'excludes marked for destruction participants from validation' do
        expect(validator.validate).to be false
      end
    end

    context 'with all participants marked for destruction' do
      before do
        race.race_participants.each do |rp|
          rp.final_place = 1
          rp.mark_for_destruction
        end
      end

      it 'returns true when all participants are destroyed' do
        expect(validator.validate).to be true
      end
    end
  end

  describe '#errors' do
    it 'initializes with empty errors array' do
      expect(validator.errors).to eq([])
    end

    it 'accumulates errors after validation' do
      race.race_participants[0].final_place = 1
      race.race_participants[1].final_place = 3  # Gap
      
      validator.validate
      expect(validator.errors.size).to eq(1)
    end
  end
end
