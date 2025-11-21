# JETSET Flutter App

A complete Flutter conversion of the JETSET travel planning application, maintaining the exact same content, structure, and information as the original Next.js version.

## Features

### Core Features
- **Modern Dashboard** - Beautiful, responsive dashboard with travel statistics and trip management
- **AI-Powered Planning** - AI trip planner and journal caption generator
- **Trip Management** - Create, organize, and track your trips
- **Expense Tracking** - Monitor travel spending with budget tracking
- **Photo Galleries** - Organize and view your travel photos
- **Statistics** - View your travel statistics and achievements
- **Memory Map** - Visualize your travel memories on a map
- **Collaboration** - Share trips and collaborate with friends
- **Settings** - Customize notifications, privacy, and integrations

### Pages
- **Home Page** - Landing page with features and authentication options
- **Dashboard** - Main dashboard with trips, expenses, and activities
- **Profile** - User profile with achievements
- **Photos** - Photo galleries from trips
- **Statistics** - Travel statistics and achievements
- **Memory Map** - Interactive map of travel memories
- **Settings** - App settings and preferences

## Getting Started

### Prerequisites
- Flutter SDK (3.10.0 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Installation

1. **Install dependencies:**
```bash
flutter pub get
```

2. **Run the app:**
```bash
flutter run
```

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── theme/
│   └── app_theme.dart       # App theme and colors
├── providers/
│   ├── trip_provider.dart   # Trip state management
│   └── expense_provider.dart # Expense state management
├── pages/
│   ├── home_page.dart       # Landing page
│   ├── dashboard_page.dart  # Main dashboard
│   ├── profile_page.dart    # User profile
│   ├── photos_page.dart     # Photo galleries
│   ├── statistics_page.dart # Travel statistics
│   ├── memory_map_page.dart # Memory map
│   └── settings_page.dart  # Settings
└── widgets/
    └── modals/
        ├── create_trip_modal.dart  # Create trip modal
        └── ai_planner_modal.dart   # AI planner modal
```

## Dependencies

- **provider** - State management
- **http** - HTTP requests
- **google_fonts** - Custom fonts
- **intl** - Date formatting
- **shared_preferences** - Local storage
- **url_launcher** - External links
- **cached_network_image** - Image caching
- **flutter_dotenv** - Environment variables

## Design

The app features a modern, clean design with:
- Gradient color schemes (purple to blue)
- Glassmorphism effects
- Smooth animations
- Mobile-first responsive design
- Touch-optimized interactions

## State Management

The app uses Provider for state management:
- `TripProvider` - Manages trips (upcoming, shared, past)
- `ExpenseProvider` - Manages expenses and budget tracking

## Notes

- The app maintains the exact same content and structure as the original Next.js version
- All features, pages, and modals have been converted to Flutter
- The UI/UX matches the original design as closely as possible
- API integration for Gemini AI can be added by implementing the API service

---

Built with ❤️ using Flutter
