require "rails_helper"

RSpec.describe RaceParticipant, type: :model do
  describe "associations" do
    it { should belong_to(:race) }
    it { should belong_to(:student) }
  end

  describe "validations" do
    let(:race) { create(:race) }
    let(:student) { create(:student) }

    # Clear default participants from factory before each test in validations
    before { race.race_participants.destroy_all }

    it { should validate_presence_of(:lane) }
    it { should validate_numericality_of(:lane).only_integer.is_greater_than(0) }

    describe "lane uniqueness" do
      before { create(:race_participant, race: race, student: student, lane: 1) }

      it "does not allow duplicate lanes in the same race" do
        duplicate = build(:race_participant, race: race, lane: 1)
        expect(duplicate).not_to be_valid
        expect(duplicate.errors[:lane]).to include("is already assigned to another student")
      end

      it "allows same lane in different races" do
        other_race = create(:race)
        other_race.race_participants.destroy_all
        participant = build(:race_participant, race: other_race, lane: 1)
        expect(participant).to be_valid
      end
    end

    describe "student uniqueness in race" do
      before { create(:race_participant, race: race, student: student, lane: 1) }

      it "does not allow same student twice in the same race" do
        duplicate = build(:race_participant, race: race, student: student, lane: 2)
        expect(duplicate).not_to be_valid
        expect(duplicate.errors[:student_id]).to include("is already in this race")
      end

      it "allows same student in different races" do
        other_race = create(:race)
        other_race.race_participants.destroy_all
        participant = build(:race_participant, race: other_race, student: student, lane: 1)
        expect(participant).to be_valid
      end
    end

    describe "final_place validations" do
      it "allows nil final_place" do
        participant = build(:race_participant, final_place: nil)
        expect(participant).to be_valid
      end

      it "validates final_place is a positive integer" do
        participant = build(:race_participant, final_place: 0)
        expect(participant).not_to be_valid
      end
    end
  end

  describe "scopes" do
    let(:race) { create(:race) }
    
    # Clear default participants from factory
    before { race.race_participants.destroy_all }
    
    let!(:p2) { create(:race_participant, race: race, lane: 1, final_place: 1) }
    let!(:p1) { create(:race_participant, race: race, lane: 3, final_place: 2) }
    let!(:p3) { create(:race_participant, race: race, lane: 2, final_place: nil) }

    describe ".ordered_by_lane" do
      it "orders by lane" do
        expect(race.race_participants.ordered_by_lane).to eq([p2, p3, p1])
      end
    end

    describe ".ordered_by_place" do
      it "orders by final place" do
        expect(race.race_participants.ordered_by_place.pluck(:final_place)).to eq([1, 2, nil])
      end
    end

    describe ".with_results" do
      it "returns only participants with final_place" do
        expect(race.race_participants.with_results).to contain_exactly(p1, p2)
      end
    end
  end
end
