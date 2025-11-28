# JETSET Flutter App

A comprehensive Flutter travel planning application with trip management, expense tracking, photo organization, and AI-powered itinerary planning.

## 📱 Overview

JETSET is a complete travel planning solution that helps users:
- Plan and organize trips with detailed itineraries
- Track expenses and manage budgets
- Store and organize travel photos
- Collaborate with friends on shared trips
- Generate AI-powered travel plans

## 🚀 Quick Start

### Prerequisites

- **Flutter SDK**: 3.10.0 or higher
- **Dart SDK**: Included with Flutter
- **Android Studio** (for Android development)
- **Xcode** (for iOS development, macOS only)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd jetset_flutter
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Install iOS dependencies** (macOS only)
   ```bash
   cd ios && pod install && cd ..
   ```

4. **Run the app**
   ```bash
   # Web
   flutter run -d chrome
   
   # Android
   flutter run -d android
   
   # iOS
   flutter run -d ios
   ```

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point and root widget
├── models/                      # Data models
│   ├── trip.dart               # Trip and TripParticipant models
│   ├── expense.dart            # Expense and ExpenseSplit models
│   ├── itinerary_item.dart     # ItineraryItem model
│   ├── photo.dart              # Photo model
│   └── trip_share.dart         # Trip sharing model
├── providers/                   # State management (Provider pattern)
│   ├── trip_provider.dart      # Trip and itinerary state
│   ├── expense_provider.dart   # Expense and budget state
│   └── photo_provider.dart     # Photo gallery state
├── services/                    # Business logic and API services
│   ├── ai_service.dart         # AI itinerary/journal generation (dummy data)
│   ├── trip_service.dart       # Trip operations
│   ├── expense_service.dart     # Expense calculations
│   └── itinerary_service.dart  # Itinerary operations
├── pages/                       # Screen/page widgets
│   ├── home_page.dart          # Onboarding and login screen
│   ├── dashboard_page.dart     # Main dashboard
│   ├── my_trips_page.dart      # Trip list view
│   ├── trip_details_page.dart  # Individual trip details
│   ├── my_expenses_page.dart   # Expense tracking
│   ├── photos_page.dart        # Photo galleries
│   ├── statistics_page.dart    # Travel statistics
│   ├── memory_map_page.dart    # Map view of trips
│   ├── profile_page.dart       # User profile
│   └── settings_page.dart      # App settings
├── widgets/                     # Reusable widgets
│   └── modals/                 # Modal dialogs
│       ├── create_trip_modal.dart
│       ├── add_expense_modal.dart
│       ├── split_expense_modal.dart
│       ├── add_itinerary_modal.dart
│       ├── add_photo_modal.dart
│       ├── ai_planner_modal.dart
│       └── ai_journal_modal.dart
├── theme/                       # App theming
│   └── app_theme.dart          # Color scheme and text styles
└── utils/                       # Utility functions
    └── platform_utils.dart     # Platform detection helpers
```

## 🏗️ Architecture

### State Management
The app uses the **Provider** pattern for state management:
- `TripProvider`: Manages trips, itineraries, and participants
- `ExpenseProvider`: Manages expenses, budgets, and spending calculations
- `PhotoProvider`: Manages photo galleries and organization

### Data Models
All data models are immutable with `copyWith` methods for updates:
- `Trip`: Represents a travel trip with dates, budget, participants
- `Expense`: Represents a travel expense with category, amount, splits
- `ItineraryItem`: Represents an itinerary entry (flight, hotel, activity, etc.)
- `Photo`: Represents a travel photo with metadata

### Services
Business logic is separated into service classes:
- `AIService`: AI-powered itinerary/journal generation (currently returns dummy data)
- `TripService`: Trip-related operations
- `ExpenseService`: Expense calculations and statistics
- `ItineraryService`: Itinerary management operations

## 📦 Dependencies

### Core Dependencies
- **provider** (^6.1.1) - State management
- **http** (^1.2.0) - HTTP requests
- **google_fonts** (^6.1.0) - Custom fonts
- **intl** (^0.19.0) - Date/time formatting
- **shared_preferences** (^2.2.2) - Local storage
- **url_launcher** (^6.2.2) - External URL handling
- **cached_network_image** (^3.3.1) - Image caching
- **flutter_dotenv** (^5.1.0) - Environment variables

### Development Dependencies
- **flutter_lints** (^3.0.2) - Linting rules

## 🎨 Design System

The app features a modern, clean design with:
- **Color Scheme**: Gradient themes (purple to blue, teal to green)
- **Typography**: Google Fonts (Poppins, Inter)
- **Components**: Glassmorphism effects, rounded corners, shadows
- **Responsive**: Mobile-first design with tablet/desktop support
- **Animations**: Smooth transitions and micro-interactions

## 🔧 Configuration

### Environment Variables
Create a `.env` file in the root directory for API keys:
```
GEMINI_API_KEY=your_api_key_here
```

**Note**: Currently, the AI service returns dummy data. To enable real AI functionality, add your Gemini API key to `.env` and update `ai_service.dart` to make actual API calls.

### Android Configuration
- **Package Name**: `com.jetset.jetset_flutter`
- **Min SDK**: 21 (Android 5.0)
- **Target SDK**: 34
- **Build Tools**: Configured in `android/app/build.gradle.kts`

### iOS Configuration
- **Bundle Identifier**: Configured in `ios/Runner.xcodeproj`
- **Min iOS**: 12.0
- **Deployment Target**: 12.0

## 🏃 Running the App

### Development
```bash
# Web (default port 3000)
flutter run -d chrome

# Web (custom port)
flutter run -d chrome --web-port=3002

# Android
flutter run -d android

# iOS
flutter run -d ios
```

### Building for Production

#### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

#### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

#### iOS
```bash
flutter build ios --release
# Then open ios/Runner.xcworkspace in Xcode to archive
```

## 📝 Code Documentation

All code files include comprehensive comments explaining:
- **Purpose**: What the file/class/function does
- **Usage**: How to use the code
- **Parameters**: What each parameter means
- **Returns**: What the function returns
- **Architecture**: How it fits into the overall system

Key files to review:
- `lib/main.dart` - App initialization and setup
- `lib/models/` - Data structure definitions
- `lib/providers/` - State management logic
- `lib/services/` - Business logic and API integration

## 🐛 Troubleshooting

### Common Issues

1. **Build errors on first run**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **iOS pod installation issues**
   ```bash
   cd ios
   pod deintegrate
   pod install
   cd ..
   ```

3. **Android build failures**
   - Ensure Android SDK is properly configured
   - Accept Android licenses: `flutter doctor --android-licenses`
   - Check `ANDROID_HOME` environment variable

4. **Web build issues**
   ```bash
   flutter clean
   flutter pub get
   flutter run -d chrome --web-port=3002
   ```

## 🔐 Security Notes

- API keys should be stored in `.env` file (not committed to git)
- `.env` is already in `.gitignore`
- For production, use secure storage for sensitive data
- Android ProGuard rules are configured for code obfuscation

## 📄 License

[Add your license information here]

## 👥 Contributing

[Add contribution guidelines here]

## 📞 Support

[Add support contact information here]

---

**Built with ❤️ using Flutter**
