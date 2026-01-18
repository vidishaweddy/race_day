class StudentsController < ApplicationController
  def index
    @students = Student.all.order(:name)
    @student = Student.new
  end

  def new
    @student = Student.new
  end

  def create
    @student = Student.new(student_params)

    if @student.save
      redirect_to students_path, notice: I18n.t('students.create.success')
    else
      @students = Student.all.order(:name)
      render :index, status: :unprocessable_content
    end
  end

  private

  def student_params
    params.require(:student).permit(:name)
  end
end
