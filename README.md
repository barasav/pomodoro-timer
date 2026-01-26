# 🍅 Pomodoro Timer

Application for managing Pomodoro technique - a time management method based on 25-minute work blocks.

## Requirements

- Ruby 3.4.4
- PostgreSQL
- Node.js (for Tailwind CSS)

## Installation and Setup

### 1. Install Dependencies

```bash
bundle install
```

### 2. Database Setup

```bash
# Create databases
bin/rails db:create

# Run migrations
bin/rails db:migrate
```

### 3. Running the Application

For development, you can use:

```bash
bin/dev
```

This command will start:
- Rails server (port 3000)
- Tailwind CSS watcher for live style reloading

Alternatively, you can run components separately:

```bash
# Rails server
bin/rails server

# Tailwind CSS watcher (in another terminal)
bin/rails tailwindcss:watch
```

The application will be available at `http://localhost:3000`

### 4. Running Tests

```bash
bin/rails test
```

## Features

### ⏱️ Timer Functionality

- **Start Timer**: 25-minute Pomodoro timer
- **Pause**: Ability to pause a running timer and continue later
- **Resume**: Continue a paused timer
- **Reset**: Clear and restart the timer

### 📊 Categories

- Assign category to Pomodoro session (e.g., "School", "Work")

### 📈 Statistics

- **Completed Pomodoros Counter**: Display of completed pomodoros count for the current day
- Track completed sessions within a single session

### 🔔 Notifications

- Automatic notification after completing a 25-minute block
- Real-time updates using Turbo Streams
- Background job for scheduling notifications

### 🎨 User Interface

- Modern and responsive design with Tailwind CSS
- Real-time updates without page refresh (Turbo)
- Intuitive timer controls

### 📱 PWA Support

- Service Worker for offline functionality
- Web App Manifest for installation as an application

## Technologies

- **Backend**: Ruby on Rails 8.1.2
- **Database**: PostgreSQL
- **Frontend**: Stimulus.js, Turbo (Hotwire)
- **Styling**: Tailwind CSS
- **Background Jobs**: Solid Queue
- **Cache**: Solid Cache
- **WebSockets**: Solid Cable (Action Cable)

## Project Structure

- `app/controllers/pomodoros_controller.rb` - Main controller for Pomodoro functionality
- `app/models/pomodoro.rb` - Model for Pomodoro session
- `app/models/category.rb` - Model for categories
- `app/javascript/controllers/timer_controller.js` - Stimulus controller for timer logic
- `app/jobs/notify_pomodoro_finish_job.rb` - Background job for notifications
- `app/views/pomodoros/` - View files for UI

## Database Schema

- **pomodoros**: Stores Pomodoro session information (started_at, finished_at, category_id)
- **categories**: Stores categories for pomodoro categorization

## Notes

- Timer runs for 25 minutes (1500 seconds)
- Timer state is stored in session
- After timer completion, option to add Pomodoro to statistics or start a new one is displayed
