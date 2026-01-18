# Clear existing data
puts "Clearing existing students..."
Student.destroy_all

# Create 20 students
puts "Creating 20 students..."

20.times do
  Student.create!(
    name: Faker::Name.unique.name
  )
end

puts "Created #{Student.count} students successfully!"
puts "Student names: #{Student.pluck(:name).join(', ')}"
