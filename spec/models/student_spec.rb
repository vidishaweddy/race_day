require "rails_helper"

RSpec.describe Student, type: :model do
  describe "associations" do
    it { should have_many(:race_participants).dependent(:destroy) }
    it { should have_many(:races).through(:race_participants) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }

    context "uniqueness" do
      subject { create(:student) }
      it { should validate_uniqueness_of(:name) }
    end
  end

  describe ".available_for_race" do
    let(:race) { create(:race) }
    let!(:student1) { create(:student, name: "Alice") }
    let!(:student2) { create(:student, name: "Bob") }
    let!(:student3) { create(:student, name: "Charlie") }

    before do
      race.race_participants.destroy_all
      create(:race_participant, race: race, student: student1, lane: 1)
    end

    it "returns students not in the race" do
      available = Student.available_for_race(race)
      expect(available).to include(student2, student3)
      expect(available).not_to include(student1)
    end

    it "returns all students for new race" do
      new_race = Race.new
      available = Student.available_for_race(new_race)
      expect(available).to include(student1, student2, student3)
    end
  end
end
