# Race Day Management System

A Ruby on Rails application for managing student races, lane assignments, and race results with comprehensive validation and tie handling.

## Features

### Race Management
- Create and edit races with multiple students
- Assign students to specific lanes
- Delete races
- Track race status (pending/completed)
- View race results and standings

### Student Management
- Add and manage students
- View student participation history
- Prevent duplicate student assignments within a race

### Validation & Business Rules
- **Minimum participants**: At least 2 students required per race
- **Unique lanes**: No duplicate lane assignments within a race
- **Unique students**: Students can only participate once per race
- **Sequential results**: Final places must be sequential (1, 2, 3, 4...) with proper tie handling
- **Tie handling**: Supports ties with automatic gap calculation (e.g., 1, 1, 3 or 1, 2, 2, 4)
- **Batch validation**: All race results validated together using the RaceResultsValidator service

### Service Architecture
- **RaceResultsValidator**: Validates all race participants' final places together before saving
- Prevents per-participant validation issues during batch updates
- Ensures data consistency across all participants

## Tech Stack

- **Ruby** 3.3.0
- **Rails** 8.0.4
- **PostgreSQL** 15
- **Tailwind CSS** v4
- **Turbo/Stimulus** for interactive UI
- **Docker & Docker Compose** for containerization
- **Importmap** for JavaScript modules

### Testing & Quality
- **RSpec** 6.1.0 for testing
- **FactoryBot** 6.4.0 for test fixtures
- **Faker** 3.2.0 for realistic test data
- **SimpleCov** for code coverage (98%+)
- **RuboCop** for code linting
- **Shoulda Matchers** 6.0 for cleaner tests

## Prerequisites

- Docker Desktop installed
- Docker Compose installed
- Basic knowledge of Docker commands

## Installation & Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd race_day
```

### 2. Build Docker Images
```bash
docker-compose build
```

This will:
- Pull Ruby 3.3.0 base image
- Install PostgreSQL client
- Install Node.js and npm
- Install all Ruby gems (defined in Gemfile)
- Install all Node packages (defined in package.json)

### 3. Start the Application
```bash
docker-compose up
```

Or run in detached mode:
```bash
docker-compose up -d
```

### 4. Create and Setup Database
In a new terminal:
```bash
docker-compose run --rm web bundle exec rails db:create db:migrate
```

### 5. Seed Database (Optional)
Load 20 sample students:
```bash
docker-compose run --rm web bundle exec rails db:seed
```

### 6. Access the Application
Open your browser and navigate to:
```
http://localhost:3000
```

## Running the Application

### Start the Server
```bash
docker-compose up
```

The application will be available at **http://localhost:3000**

### Stop the Server
```bash
docker-compose down
```

### Restart the Server
```bash
docker-compose restart web
```

### View Logs
```bash
# All logs
docker-compose logs -f

# Web container only
docker-compose logs -f web

# Database container only
docker-compose logs -f db
```

## Running Tests

### Run All Tests
```bash
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec
```

### Run Specific Test File
```bash
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/models/race_spec.rb
```

### Run Specific Test
```bash
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/models/race_spec.rb:10
```

### Run Tests by Type
```bash
# Model tests only
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/models

# Controller tests only
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/controllers

# Service tests only
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/services
```

### View Code Coverage
After running tests, SimpleCov generates a coverage report at:
```
coverage/index.html
```

Current coverage: **98.01%** (148/151 lines)

### Test Summary
- **100 examples, 0 failures**
- Model tests: 48 examples
- Controller tests: 34 examples
- Service tests: 18 examples

## Database Management

### Create Database
```bash
docker-compose run --rm web bundle exec rails db:create
```

### Run Migrations
```bash
docker-compose run --rm web bundle exec rails db:migrate
```

### Rollback Migration
```bash
docker-compose run --rm web bundle exec rails db:rollback
```

### Reset Database
```bash
docker-compose run --rm web bundle exec rails db:reset
```

### Access Rails Console
```bash
docker-compose run --rm web bundle exec rails console
```

### Access PostgreSQL Console
```bash
docker-compose exec db psql -U postgres race_day_development
```

## Code Quality

### Run RuboCop Linter
```bash
docker-compose run --rm web bundle exec rubocop
```

### Auto-fix RuboCop Issues
```bash
docker-compose run --rm web bundle exec rubocop -a
```

## Application Functionalities

### 1. Race Management

#### Create a New Race
1. Navigate to "Races" → "New Race"
2. Enter race name and date
3. Add participants by selecting students and assigning lanes
4. Click "Add Participant" to add more rows
5. Click "Create Race"

**Validations:**
- Race must have at least 2 participants
- Lane numbers must be unique
- Students cannot be duplicated in the same race

#### Edit a Race
1. Navigate to race details
2. Click "Edit" button (only available for pending races)
3. Modify participants, lanes, or race details
4. Click "Update Race"

**Note:** Edit button is hidden for completed races to maintain data integrity.

#### Enter Race Results
1. Navigate to race details
2. Click "Enter Results" button (only for pending races)
3. Enter final place for each participant
4. Submit results

**Validation:**
- Places must be sequential: 1, 2, 3, 4...
- Ties are supported: 1, 1, 3, 4 or 1, 2, 2, 4, 5
- After a tie, the next place skips appropriately (e.g., after two 1st places, next is 3rd)

#### View Race Results
Completed races display:
- Podium standings (sorted by place)
- All participants with their lanes and final places
- Race status badge (completed/pending)

### 2. Student Management

#### Add Students
1. Navigate to "Students" → "New Student"
2. Enter student name
3. Click "Create Student"

**Validation:**
- Student names must be unique

#### View Student History
- View all races a student has participated in
- See their performance across different races

### 3. Navigation Features

- **Home page**: Quick access to all races
- **Race index**: List of all races with status indicators
- **Student index**: List of all students
- **Responsive design**: Works on desktop and mobile devices

### 4. UI Features

- **Dynamic participant rows**: Add/remove participants without page reload
- **Turbo-powered navigation**: Fast page transitions
- **Tailwind CSS styling**: Modern, clean interface
- **Color-coded status badges**: Visual indicators for race status
- **Hover effects**: Interactive feedback on clickable elements
- **Confirmation dialogs**: Prevent accidental deletions

## Project Structure

```
race_day/
├── app/
│   ├── controllers/
│   │   ├── races_controller.rb      # Race CRUD and results
│   │   └── students_controller.rb    # Student management
│   ├── models/
│   │   ├── race.rb                   # Race model with validations
│   │   ├── race_participant.rb       # Join model
│   │   └── student.rb                # Student model
│   ├── services/
│   │   └── race_results_validator.rb # Batch validation service
│   ├── views/
│   │   ├── races/                    # Race views
│   │   └── students/                 # Student views
│   └── javascript/
│       ├── application.js            # JS entry point
│       └── race_participants.js      # Dynamic participant management
├── config/
│   ├── database.yml                  # Database configuration
│   ├── importmap.rb                  # JavaScript imports
│   └── locales/
│       └── en.yml                    # Internationalization
├── db/
│   ├── migrate/                      # Database migrations
│   └── seeds.rb                      # Sample data
├── spec/
│   ├── controllers/                  # Controller tests
│   ├── models/                       # Model tests
│   ├── services/                     # Service tests
│   └── factories/                    # Test data factories
├── docker-compose.yml                # Docker services
├── Dockerfile                        # Docker image definition
└── Gemfile                          # Ruby dependencies
```

## Troubleshooting

### Port Already in Use
If port 3000 is already in use:
```bash
# Find and kill the process
lsof -ti:3000 | xargs kill -9

# Or change the port in docker-compose.yml
ports:
  - "3001:3000"
```

### Database Connection Issues
```bash
# Ensure database container is running
docker-compose ps

# Recreate database
docker-compose run --rm web bundle exec rails db:drop db:create db:migrate
```

### JavaScript Not Loading
```bash
# Clear assets and restart
docker-compose run --rm web bundle exec rails assets:clobber
docker-compose restart web
```

### Docker Cache Issues
```bash
# Rebuild without cache
docker-compose build --no-cache
docker-compose up
```

### Reset Everything
```bash
# Stop and remove all containers, volumes, and images
docker-compose down
docker system prune -f
docker volume prune -f

# Rebuild from scratch
docker-compose build --no-cache
docker-compose up
```

## Development Workflow

### Making Changes

1. **Edit code** in your local editor
2. **Changes auto-reload** (Rails development mode)
3. **Run tests** to verify functionality
4. **Check code quality** with RuboCop
5. **Commit changes** with descriptive messages

### Adding New Features

1. Create a new branch
2. Write failing tests first (TDD)
3. Implement the feature
4. Ensure all tests pass
5. Check code coverage
6. Submit for review

## License

This project is available for educational purposes.

## Contributors

- Development Team

## Support

For issues or questions, please check the troubleshooting section or contact the development team.
- Run migrations
- Build Tailwind CSS
- Start the Rails server

### Running Tests

```bash
docker-compose run web bundle exec rspec
```

### Running RuboCop

```bash
docker-compose run web bundle exec rubocop
```

### Stopping the Application

```bash
docker-compose down
```

### Resetting the Database

```bash
docker-compose down -v
docker-compose up --build
```

## Usage

1. **Add Students**: Navigate to the Students page (http://localhost:3000/students) and add students who will participate in races

2. **Create a Race**: Go to Races (http://localhost:3000/races) and create a new race, assigning students to lanes

3. **Enter Results**: After the race, click "Enter Results" and input the final place for each student

4. **View Results**: See the results on the race details page with proper tie handling

## Validation Rules

### Race Creation
- A race must have at least 2 students
- Each lane can only have one student
- A student can only be in one lane per race

### Results Entry
- Final places must be sequential (1, 2, 3, 4...)
- Ties are handled correctly:
  - Two 1st places → next is 3rd (1, 1, 3)
  - Three 1st places → next is 4th (1, 1, 1, 4)
  - This applies to any position (e.g., 1, 2, 2, 4 is valid)
- No gaps allowed (e.g., 1, 2, 4 is invalid)

## Project Structure

```
race_day/
├── app/
│   ├── assets/
│   │   ├── tailwind/          # Tailwind CSS source
│   │   └── builds/            # Compiled CSS
│   ├── controllers/           # Rails controllers
│   ├── models/                # ActiveRecord models
│   └── views/                 # ERB templates
├── config/                    # Rails configuration
├── db/
│   └── migrate/              # Database migrations
├── spec/                      # RSpec tests
│   ├── models/
│   ├── controllers/
│   └── factories/
├── docker-compose.yml         # Docker Compose configuration
├── Dockerfile                 # Docker image definition
└── README.md                  # This file
```

## Database Schema

### Students
- `id`: Primary key
- `name`: Student name (unique)
- `created_at`, `updated_at`

### Races
- `id`: Primary key
- `name`: Race name
- `race_date`: Optional race date/time
- `status`: `pending` or `completed`
- `created_at`, `updated_at`

### RaceParticipants
- `id`: Primary key
- `race_id`: Foreign key to races
- `student_id`: Foreign key to students
- `lane`: Lane number (unique per race)
- `final_place`: Final position (nullable)
- `created_at`, `updated_at`

## Testing

The application includes comprehensive RSpec tests:

- **Model specs**: Test all validations, associations, and business logic
- **Controller specs**: Test all controller actions
- **Factory specs**: FactoryBot factories for test data

All validation rules including tie handling are thoroughly tested.

## Docker Configuration

The application uses two services:

- **db**: PostgreSQL 15 database
- **web**: Rails application server

Volumes:
- `postgres_data`: Persists database data
- `bundle_cache`: Caches Ruby gems
- `node_modules`: Caches Node packages

## Troubleshooting

### Port 3000 already in use
```bash
# Stop other services using port 3000 or change the port in docker-compose.yml
```

### Database connection issues
```bash
# Rebuild with fresh volumes
docker-compose down -v
docker-compose up --build
```

### Asset compilation issues
```bash
# The app uses Tailwind CSS v4 which compiles on container start
# Check logs: docker-compose logs web
```

## License

This project is available for educational purposes.
