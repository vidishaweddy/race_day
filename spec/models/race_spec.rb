require "rails_helper"

RSpec.describe Race, type: :model do
  describe "associations" do
    it { should have_many(:race_participants).dependent(:destroy) }
    it { should have_many(:students).through(:race_participants) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:status) }
    it { should validate_inclusion_of(:status).in_array(%w[pending completed]) }

    describe "minimum participants validation" do
      it "requires at least 2 participants on create" do
        race = Race.new(name: "Test Race")
        race.race_participants.build(student: create(:student), lane: 1)

        expect(race).not_to be_valid
        expect(race.errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.minimum_participants'))
      end

      it "is valid with 2 or more participants" do
        race = Race.new(name: "Test Race")
        race.race_participants.build(student: create(:student), lane: 1)
        race.race_participants.build(student: create(:student), lane: 2)

        expect(race).to be_valid
      end
    end

    describe "duplicate lane validation" do
      it "does not allow duplicate lanes" do
        race = Race.new(name: "Test Race")
        student1 = create(:student)
        student2 = create(:student)
        race.race_participants.build(student: student1, lane: 1)
        race.race_participants.build(student: student2, lane: 1)

        expect(race).not_to be_valid
        expect(race.errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_lane'))
      end
    end

    describe "duplicate student validation" do
      it "does not allow same student in multiple lanes" do
        race = Race.new(name: "Test Race")
        student = create(:student)
        race.race_participants.build(student: student, lane: 1)
        race.race_participants.build(student: student, lane: 2)

        expect(race).not_to be_valid
        expect(race.errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_student'))
      end
    end

    describe "final places sequence validation" do
      it "validates sequential places" do
        race = create(:race, :with_participants, participants_count: 3)
        race.race_participants[0].final_place = 1
        race.race_participants[1].final_place = 2
        race.race_participants[2].final_place = 4  # Gap!

        expect(race).not_to be_valid
        expect(race.errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence'))
      end

      it "allows valid sequential places" do
        race = create(:race, :with_participants, participants_count: 3)
        race.race_participants[0].update!(final_place: 1)
        race.race_participants[1].update!(final_place: 2)
        race.race_participants[2].update!(final_place: 3)
        race.reload

        expect(race).to be_valid
      end

      it "allows ties" do
        race = create(:race, :with_participants, participants_count: 3)
        race.race_participants[0].update!(final_place: 1)
        race.race_participants[1].update!(final_place: 1)
        race.race_participants[2].update!(final_place: 3)
        race.reload

        expect(race).to be_valid
      end
    end
  end

  describe "#completed?" do
    it "returns true when status is completed" do
      race = build(:race, :completed)
      expect(race.completed?).to be true
    end

    it "returns false when status is pending" do
      race = build(:race, status: "pending")
      expect(race.completed?).to be false
    end
  end

  describe "#pending?" do
    it "returns true when status is pending" do
      race = build(:race, status: "pending")
      expect(race.pending?).to be true
    end

    it "returns false when status is completed" do
      race = build(:race, :completed)
      expect(race.pending?).to be false
    end
  end

  describe "#results_entered?" do
    let(:race) { create(:race, :with_participants, participants_count: 3) }

    it "returns false when not all results are entered" do
      race.race_participants.first.update(final_place: 1)
      expect(race.results_entered?).to be false
    end

    it "returns true when all results are entered" do
      race.race_participants.each_with_index do |participant, index|
        participant.update(final_place: index + 1)
      end
      expect(race.results_entered?).to be true
    end
  end

  describe "#mark_as_completed!" do
    it "updates status to completed" do
      race = create(:race, :with_participants)
      race.mark_as_completed!
      expect(race.status).to eq("completed")
    end
  end

  describe "#results_by_place" do
    let(:race) { create(:race, :with_participants, participants_count: 4) }

    before do
      # Update in order to avoid validation errors (1, 2, 3, 4)
      race.race_participants[1].update(final_place: 1)
      race.race_participants[0].update(final_place: 2)
      race.race_participants[3].update(final_place: 3)
      race.race_participants[2].update(final_place: 4)
    end

    it "returns participants ordered by final place" do
      results = race.results_by_place
      expect(results.map(&:final_place)).to eq([1, 2, 3, 4])
    end

    it "excludes participants without results" do
      race.race_participants.last.update(final_place: nil)
      results = race.results_by_place
      expect(results.count).to eq(3)
    end
  end
end
