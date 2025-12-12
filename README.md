# Lottomatica Moving Helper

Your offline companion for an organized, stress-free move. A Flutter application designed to help you manage every step of your moving process.

## Features

### 📦 Boxes & Items
- Create and manage packing boxes
- Label boxes with colors and names
- Track packing status (In Progress/Ready)
- Add detailed item lists to each box

### 🗓️ Move Planner
- Set your moving date
- Create and manage moving tasks
- Set reminders for important deadlines
- Track task completion status

### 📋 Checklists
- Built-in comprehensive checklists for common moving scenarios
- Create custom checklists
- Track progress with visual indicators
- Mark tasks as completed

### 🏠 New Home Tasks
- Essential tasks for settling into your new home
- Save your new home address
- Add custom notes and reminders
- Track completion of setup tasks

### 🧠 Moving Tips
- Practical advice for efficient packing
- Tips for moving with children and pets
- Guidance on choosing movers
- Cleaning and organization strategies

### 📊 Move Statistics
- Visual progress tracking
- Overall completion percentage
- Individual section progress
- Motivational messages

## Screenshots

The app includes:
1. **Splash Screen** - Branded loading screen
2. **Welcome Screen** - Introduction and getting started
3. **Dashboard** - Central navigation hub
4. **Boxes & Items** - Box management
5. **Move Planner** - Task planning and scheduling
6. **Checklists** - Task lists and progress tracking
7. **New Home Tasks** - Post-move organization
8. **Moving Tips** - Helpful advice and guidance
9. **Move Statistics** - Progress monitoring
10. **About** - App information and features

## Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd moving_guru
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Dependencies

The app uses the following key packages:
- `shared_preferences` - Local data storage
- `intl` - Date formatting and localization
- `flutter_local_notifications` - Local notifications
- `permission_handler` - Device permissions

## Architecture

The app follows a clean architecture pattern with:
- **Models** - Data structures for boxes, tasks, and checklists
- **Services** - Business logic and data management
- **Screens** - UI components and user interactions
- **Utils** - Shared utilities and constants

## Data Storage

All data is stored locally using SharedPreferences, ensuring:
- Complete offline functionality
- Fast data access
- Privacy and security
- No internet connection required

## Design Features

- Modern Material Design 3
- Consistent color scheme
- Responsive layout
- Smooth animations and transitions
- Intuitive navigation

## Color Scheme

The app uses a carefully selected color palette:
- **Primary**: Blue (#2196F3)
- **Accent**: Orange (#FF9800)
- **Success**: Green (#4CAF50)
- **Warning**: Yellow (#FFC107)
- **Error**: Red (#F44336)

## Contributing

This is a personal project, but suggestions and improvements are welcome.

## License

This project is for educational and personal use.

---

**Lottomatica Moving Helper** - Making your move organized and stress-free! 🏠📦✨
