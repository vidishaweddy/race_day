require "rails_helper"

RSpec.describe RacesController, type: :controller do
  describe "GET #index" do
    it "returns a successful response" do
      get :index
      expect(response).to be_successful
    end

    it "assigns all races ordered by created_at desc" do
      race1 = create(:race, :with_participants, created_at: 1.day.ago)
      race2 = create(:race, :with_participants, created_at: 2.days.ago)
      get :index
      expect(assigns(:races)).to eq([race1, race2])
    end
  end

  describe "GET #show" do
    let(:race) { create(:race, :with_participants) }

    it "returns a successful response" do
      get :show, params: { id: race.id }
      expect(response).to be_successful
    end

    it "assigns the race and participants" do
      get :show, params: { id: race.id }
      expect(assigns(:race)).to eq(race)
      expect(assigns(:participants)).to match_array(race.race_participants)
    end
  end

  describe "GET #new" do
    it "returns a successful response" do
      get :new
      expect(response).to be_successful
    end

    it "assigns a new race and students" do
      student = create(:student)
      get :new
      expect(assigns(:race)).to be_a_new(Race)
      expect(assigns(:students)).to include(student)
    end
  end

  describe "POST #create" do
    let(:student1) { create(:student) }
    let(:student2) { create(:student) }

    context "with valid parameters" do
      let(:valid_params) do
        {
          race: {
            name: "100m Dash",
            race_participants_attributes: {
              "0" => { student_id: student1.id, lane: 1 },
              "1" => { student_id: student2.id, lane: 2 }
            }
          }
        }
      end

      it "creates a new race" do
        expect {
          post :create, params: valid_params
        }.to change(Race, :count).by(1)
      end

      it "redirects to the created race" do
        post :create, params: valid_params
        expect(response).to redirect_to(Race.last)
        expect(flash[:notice]).to eq(I18n.t('races.create.success'))
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          race: {
            name: "",
            race_participants_attributes: {
              "0" => { student_id: student1.id, lane: 1 }
            }
          }
        }
      end

      it "does not create a new race" do
        expect {
          post :create, params: invalid_params
        }.not_to change(Race, :count)
      end

      it "renders the new template" do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "with duplicate lane" do
      let(:duplicate_lane_params) do
        {
          race: {
            name: "100m Dash",
            race_participants_attributes: {
              "0" => { student_id: student1.id, lane: 1 },
              "1" => { student_id: student2.id, lane: 1 }
            }
          }
        }
      end

      it "does not create a race with duplicate lanes" do
        expect {
          post :create, params: duplicate_lane_params
        }.not_to change(Race, :count)
      end

      it "shows duplicate lane error" do
        post :create, params: duplicate_lane_params
        expect(assigns(:race).errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_lane'))
      end
    end

    context "with duplicate student" do
      let(:duplicate_student_params) do
        {
          race: {
            name: "100m Dash",
            race_participants_attributes: {
              "0" => { student_id: student1.id, lane: 1 },
              "1" => { student_id: student1.id, lane: 2 }
            }
          }
        }
      end

      it "does not create a race with duplicate students" do
        expect {
          post :create, params: duplicate_student_params
        }.not_to change(Race, :count)
      end

      it "shows duplicate student error" do
        post :create, params: duplicate_student_params
        expect(assigns(:race).errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_student'))
      end
    end
  end

  describe "GET #edit" do
    let(:race) { create(:race, :with_participants) }
    let!(:available_student) { create(:student) }

    it "returns a successful response" do
      get :edit, params: { id: race.id }
      expect(response).to be_successful
    end

    it "assigns the race and available students" do
      get :edit, params: { id: race.id }
      expect(assigns(:race)).to eq(race)
      expect(assigns(:students)).to be_present
    end
  end

  describe "PATCH #update" do
    let(:race) { create(:race, :with_participants) }

    context "with valid parameters" do
      let(:valid_params) do
        {
          id: race.id,
          race: {
            name: "Updated Race Name"
          }
        }
      end

      it "updates the race" do
        patch :update, params: valid_params
        race.reload
        expect(race.name).to eq("Updated Race Name")
      end

      it "redirects to the race" do
        patch :update, params: valid_params
        expect(response).to redirect_to(race)
        expect(flash[:notice]).to eq(I18n.t('races.update.success'))
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          id: race.id,
          race: {
            name: ""
          }
        }
      end

      it "does not update the race" do
        original_name = race.name
        patch :update, params: invalid_params
        race.reload
        expect(race.name).to eq(original_name)
      end

      it "renders the edit template" do
        patch :update, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "with duplicate lane" do
      let(:student1) { create(:student) }
      let(:student2) { create(:student) }
      let(:race) { create(:race) }
      
      before do
        race.race_participants.destroy_all
        race.race_participants.create!(student: student1, lane: 1)
      end

      let(:duplicate_lane_params) do
        {
          id: race.id,
          race: {
            name: race.name,
            race_participants_attributes: {
              "0" => { id: race.race_participants.first.id, student_id: student1.id, lane: 1 },
              "1" => { student_id: student2.id, lane: 1 }
            }
          }
        }
      end

      it "does not allow duplicate lanes" do
        patch :update, params: duplicate_lane_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(assigns(:race).errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_lane'))
      end
    end

    context "with duplicate student" do
      let(:student) { create(:student) }
      let(:race) { create(:race) }
      
      before do
        race.race_participants.destroy_all
        race.race_participants.create!(student: student, lane: 1)
      end

      let(:duplicate_student_params) do
        {
          id: race.id,
          race: {
            name: race.name,
            race_participants_attributes: {
              "0" => { id: race.race_participants.first.id, student_id: student.id, lane: 1 },
              "1" => { student_id: student.id, lane: 2 }
            }
          }
        }
      end

      it "does not allow duplicate students" do
        patch :update, params: duplicate_student_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(assigns(:race).errors[:base]).to include(I18n.t('activerecord.errors.models.race.attributes.base.duplicate_student'))
      end
    end
  end

  describe "PATCH #update_results" do
    let(:race) { create(:race, :with_participants, participants_count: 3) }
    let!(:participants) { race.race_participants.order(:id).to_a }

    context "with valid results" do
      let(:valid_results) do
        {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 },
              "1" => { id: participants[1].id, final_place: 2 },
              "2" => { id: participants[2].id, final_place: 3 }
            }
          }
        }
      end

      it "updates the results" do
        patch :update_results, params: valid_results
        race.reload
        expect(race.race_participants.pluck(:final_place).compact.sort).to eq([1, 2, 3])
      end

      it "marks race as completed when all results are entered" do
        patch :update_results, params: valid_results
        race.reload
        expect(race.status).to eq("completed")
      end

      it "redirects to the race" do
        patch :update_results, params: valid_results
        pp race.errors.full_messages
        expect(response).to redirect_to(race)
        expect(flash[:notice]).to eq(I18n.t('races.update_results.success'))
      end
    end

    context "with invalid results (gaps in places)" do
      let(:invalid_results) do
        {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: race.race_participants[0].id, final_place: 1 },
              "1" => { id: race.race_participants[1].id, final_place: 2 },
              "2" => { id: race.race_participants[2].id, final_place: 4 }
            }
          }
        }
      end

      it "does not update the results" do
        original_places = race.race_participants.pluck(:final_place)
        patch :update_results, params: invalid_results
        race.reload
        expect(race.race_participants.pluck(:final_place)).to eq(original_places)
      end

      it "renders the results template with error" do
        patch :update_results, params: invalid_results
        expect(response).to have_http_status(:unprocessable_entity)
        expect(flash.now[:alert]).to include(I18n.t('activerecord.errors.models.race.attributes.base.invalid_places_sequence'))
      end
    end

    context "with tie handling" do
      let(:tie_results) do
        {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 },
              "1" => { id: participants[1].id, final_place: 1 },
              "2" => { id: participants[2].id, final_place: 3 }
            }
          }
        }
      end

      it "allows valid tie scenarios" do
        patch :update_results, params: tie_results
        race.reload
        expect(race.race_participants.pluck(:final_place).compact.sort).to eq([1, 1, 3])
      end
    end

    context "validator integration" do
      it "uses RaceResultsValidator to validate results before saving" do
        validator_double = instance_double(RaceResultsValidator)
        allow(RaceResultsValidator).to receive(:new).and_return(validator_double)
        allow(validator_double).to receive(:validate).and_return(true)
        allow(validator_double).to receive(:errors).and_return([])

        valid_results = {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 },
              "1" => { id: participants[1].id, final_place: 2 },
              "2" => { id: participants[2].id, final_place: 3 }
            }
          }
        }

        patch :update_results, params: valid_results

        expect(RaceResultsValidator).to have_received(:new).with(race)
        expect(validator_double).to have_received(:validate)
      end

      it "does not save when validator returns false" do
        validator_double = instance_double(RaceResultsValidator)
        allow(RaceResultsValidator).to receive(:new).and_return(validator_double)
        allow(validator_double).to receive(:validate).and_return(false)
        allow(validator_double).to receive(:errors).and_return(["Invalid places sequence"])

        invalid_results = {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 },
              "1" => { id: participants[1].id, final_place: 3 },
              "2" => { id: participants[2].id, final_place: 5 }
            }
          }
        }

        expect {
          patch :update_results, params: invalid_results
          race.reload
        }.not_to change { race.race_participants.pluck(:final_place) }

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "adds validator errors to race errors" do
        validator_double = instance_double(RaceResultsValidator)
        allow(RaceResultsValidator).to receive(:new).and_return(validator_double)
        allow(validator_double).to receive(:validate).and_return(false)
        allow(validator_double).to receive(:errors).and_return(["Custom validation error"])

        invalid_results = {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 }
            }
          }
        }

        patch :update_results, params: invalid_results

        expect(assigns(:race).errors[:base]).to include("Custom validation error")
      end

      it "validates all participants together, not individually" do
        # This test ensures the validator sees the complete picture
        validator = instance_spy(RaceResultsValidator, validate: true, errors: [])
        allow(RaceResultsValidator).to receive(:new).and_return(validator)

        results_with_multiple_changes = {
          id: race.id,
          race: {
            race_participants_attributes: {
              "0" => { id: participants[0].id, final_place: 1 },
              "1" => { id: participants[1].id, final_place: 2 },
              "2" => { id: participants[2].id, final_place: 3 }
            }
          }
        }

        patch :update_results, params: results_with_multiple_changes

        # Validator should be called exactly once with the race containing all changes
        expect(RaceResultsValidator).to have_received(:new).once
        expect(validator).to have_received(:validate).once
      end
    end
  end

  describe "DELETE #destroy" do
    let!(:race) { create(:race, :with_participants) }

    it "destroys the race" do
      expect {
        delete :destroy, params: { id: race.id }
      }.to change(Race, :count).by(-1)
    end

    it "redirects to races index" do
      delete :destroy, params: { id: race.id }
      expect(response).to redirect_to(races_url)
      expect(flash[:notice]).to eq(I18n.t('races.destroy.success'))
    end
  end
end
