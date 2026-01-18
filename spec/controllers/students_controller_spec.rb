require "rails_helper"

RSpec.describe StudentsController, type: :controller do
  describe "GET #index" do
    it "returns a successful response" do
      get :index
      expect(response).to be_successful
    end

    it "assigns all students ordered by name" do
      student_b = create(:student, name: "Bob")
      student_a = create(:student, name: "Alice")
      get :index
      expect(assigns(:students)).to eq([student_a, student_b])
    end

    it "assigns a new student" do
      get :index
      expect(assigns(:student)).to be_a_new(Student)
    end
  end

  describe "POST #create" do
    context "with valid parameters" do
      let(:valid_params) { { student: { name: "John Doe" } } }

      it "creates a new student" do
        expect {
          post :create, params: valid_params
        }.to change(Student, :count).by(1)
      end

      it "redirects to students index" do
        post :create, params: valid_params
        expect(response).to redirect_to(students_path)
        expect(flash[:notice]).to eq(I18n.t('students.create.success'))
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { student: { name: "" } } }

      it "does not create a new student" do
        expect {
          post :create, params: invalid_params
        }.not_to change(Student, :count)
      end

      it "renders the index template" do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with duplicate name" do
      let!(:existing_student) { create(:student, name: "John Doe") }
      let(:duplicate_params) { { student: { name: "John Doe" } } }

      it "does not create a duplicate student" do
        expect {
          post :create, params: duplicate_params
        }.not_to change(Student, :count)
      end
    end
  end
end
