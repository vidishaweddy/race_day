class RacesController < ApplicationController
  before_action :set_race, only: [:show, :edit, :update, :destroy, :results, :update_results]

  def index
    @races = Race.all.order(created_at: :desc)
  end

  def show
    @participants = @race.race_participants.includes(:student).ordered_by_lane
  end

  def new
    @race = Race.new
    @students = Student.all.order(:name)
  end

  def create
    @race = Race.new(race_params)

    if @race.save
      redirect_to @race, notice: I18n.t('races.create.success')
    else
      @students = Student.all.order(:name)
      render :new, status: :unprocessable_content
    end
  end

  def edit
    # Include both available students and students already in the race
    assigned_student_ids = @race.race_participants.pluck(:student_id)
    available_students = Student.available_for_race(@race).order(:name)
    assigned_students = Student.where(id: assigned_student_ids).order(:name)
    @students = (available_students + assigned_students).uniq.sort_by(&:name)
  end

  def update
    if @race.update(race_params)
      redirect_to @race, notice: I18n.t('races.update.success')
    else
      # Include both available students and students already in the race
      assigned_student_ids = @race.race_participants.pluck(:student_id)
      available_students = Student.available_for_race(@race).order(:name)
      assigned_students = Student.where(id: assigned_student_ids).order(:name)
      @students = (available_students + assigned_students).uniq.sort_by(&:name)
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @race.destroy
    redirect_to races_url, notice: I18n.t('races.destroy.success')
  end

  def results
    @participants = @race.race_participants.includes(:student).ordered_by_lane
  end

  def update_results
    @race.assign_attributes(race_params)
    validator = RaceResultsValidator.new(@race)
    
    if validator.validate && @race.save
      @race.mark_as_completed! if @race.results_entered?
      redirect_to @race, notice: I18n.t('races.update_results.success')
    else
      @participants = @race.race_participants.includes(:student).ordered_by_lane
      validator.errors.each { |error| @race.errors.add(:base, error) }
      flash.now[:alert] = @race.errors.full_messages.join(', ')
      render :results, status: :unprocessable_content
    end
  end

  private

  def set_race
    @race = Race.find(params[:id])
  end

  def race_params
    params.require(:race).permit(
      :name,
      :race_date,
      race_participants_attributes: [:id, :student_id, :lane, :final_place, :_destroy]
    )
  end
end
