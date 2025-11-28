# Code Structure & Documentation Guide

This document explains the codebase structure and how to navigate it as a Flutter developer.

## 📚 Code Documentation

All code files include comprehensive comments explaining:
- **File Purpose**: What the file does
- **Class/Function Purpose**: What each class/function does
- **Parameters**: What each parameter means
- **Usage Examples**: How to use the code
- **Architecture Notes**: How it fits into the system

## 🗂️ File Organization

### Models (`lib/models/`)
Data structure definitions - all immutable with `copyWith` methods:
- `trip.dart` - Trip and TripParticipant models
- `expense.dart` - Expense and ExpenseSplit models
- `itinerary_item.dart` - ItineraryItem model
- `photo.dart` - Photo model
- `trip_share.dart` - Trip sharing model

### Providers (`lib/providers/`)
State management using Provider pattern:
- `trip_provider.dart` - Trip and itinerary state
- `expense_provider.dart` - Expense and budget state
- `photo_provider.dart` - Photo gallery state

### Services (`lib/services/`)
Business logic and API integration:
- `ai_service.dart` - AI itinerary/journal (currently dummy data)
- `trip_service.dart` - Trip operations
- `expense_service.dart` - Expense calculations
- `itinerary_service.dart` - Itinerary management

### Pages (`lib/pages/`)
Main screen widgets:
- `home_page.dart` - Onboarding/login
- `dashboard_page.dart` - Main dashboard
- `my_trips_page.dart` - Trip list
- `trip_details_page.dart` - Individual trip view
- `my_expenses_page.dart` - Expense tracking
- `photos_page.dart` - Photo galleries
- `statistics_page.dart` - Travel stats
- `memory_map_page.dart` - Map view
- `profile_page.dart` - User profile
- `settings_page.dart` - App settings

### Widgets (`lib/widgets/modals/`)
Reusable modal dialogs:
- `create_trip_modal.dart` - Create new trip
- `add_expense_modal.dart` - Add expense entry
- `split_expense_modal.dart` - Split expense among participants
- `add_itinerary_modal.dart` - Add itinerary item
- `add_photo_modal.dart` - Add photo to trip
- `ai_planner_modal.dart` - AI itinerary generation
- `ai_journal_modal.dart` - AI journal caption generation

## 🔍 Key Patterns

### State Management
```dart
// Access provider
final tripProvider = Provider.of<TripProvider>(context);

// Read data
final trips = tripProvider.trips;

// Update data
tripProvider.addTrip(newTrip);
```

### Model Updates
```dart
// Immutable updates using copyWith
final updatedTrip = trip.copyWith(
  name: 'New Name',
  budget: 5000.0,
);
```

### Navigation
```dart
// Navigate to new page
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => TripDetailsPage(trip: trip)),
);

// Navigate and replace
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => DashboardPage()),
);
```

## 🚫 What Was Removed

The following files were removed to reduce confusion:
- Duplicate iOS config files (`Generated 2.xcconfig`, etc.)
- Duplicate iOS export scripts
- Redundant documentation files (consolidated into README.md)
- Build artifacts (handled by `.gitignore`)

## ✅ What Was Added

- Comprehensive code comments in all files
- Clear file headers explaining purpose
- Updated README with complete setup instructions
- This structure guide

## 📝 Notes for Developers

1. **AI Service**: Currently returns dummy data. To enable real AI:
   - Add `GEMINI_API_KEY` to `.env`
   - Update `ai_service.dart` to make actual API calls

2. **State Management**: Uses Provider pattern - all state changes trigger `notifyListeners()`

3. **Data Models**: All models are immutable - use `copyWith` for updates

4. **Platform Detection**: Use `PlatformUtils` for platform-specific code

5. **Theming**: Colors and styles defined in `app_theme.dart`

## 🔧 Common Tasks

### Adding a New Page
1. Create file in `lib/pages/`
2. Add header comment explaining purpose
3. Add route in `main.dart` if needed
4. Add navigation from appropriate location

### Adding a New Model
1. Create file in `lib/models/`
2. Define immutable class with `copyWith` method
3. Add to appropriate provider if needed

### Adding a New Provider
1. Create file in `lib/providers/`
2. Extend `ChangeNotifier`
3. Add to `MultiProvider` in `main.dart`
4. Call `notifyListeners()` on state changes

---

**For detailed setup instructions, see README.md**

