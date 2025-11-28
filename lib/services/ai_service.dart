/// AI Service
/// 
/// Service for interacting with Google Gemini AI API.
/// Currently returns dummy/mock data for local development.
/// 
/// NOTE: This service has been configured to return dummy data instead of
/// making actual API calls. To enable real AI functionality:
/// 1. Add GEMINI_API_KEY to .env file
/// 2. Replace dummy return statements with actual API calls
/// 
/// Features:
/// - Generate travel itineraries based on destination, duration, style, budget
/// - Generate journal entry captions for photos
/// 
/// API Endpoint: Google Gemini API (generativelanguage.googleapis.com)
/// 
/// Usage:
/// ```dart
/// final itinerary = await AIService.generateItinerary(
///   destination: 'Paris',
///   duration: '5 days',
///   travelStyle: 'balanced',
///   budget: 'medium',
/// );
/// ```

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Service for interacting with Google Gemini AI API
class AIService {
  /// Get Gemini API key from environment variables
  /// Returns null if .env file is not configured
  static String? get _apiKey => dotenv.env['GEMINI_API_KEY'];

  // Available Gemini models (in order of preference):
  // 1. gemini-2.5-flash - Latest fast model (TESTED & WORKING ✅)
  // 2. gemini-1.5-flash - Fast, cost-effective, good for most tasks
  // 3. gemini-1.5-pro - More capable, better reasoning
  // 4. gemini-pro - Older but still available (fallback)

  static const String _defaultModel = 'gemini-pro'; // Default to stable text model

  // Updated to use the correct Gemini API endpoint
  static String _getApiUrl({String? model}) {
    final apiKey = _apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key not found. Please check your .env file.');
    }
    final modelName = model ?? _defaultModel;
    return 'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey';
  }

  /// Generate an itinerary using Gemini AI
  ///
  /// [destination] - The travel destination
  /// [duration] - Number of days for the trip
  /// [travelStyle] - Travel style (relaxed, balanced, adventure, luxury, budget)
  /// [budget] - Budget level (budget, medium, high, luxury)
  /// [interests] - List of interests (e.g., ["Museums & Culture", "Food & Dining"])
  /// [companions] - Who is traveling (friends, family, partner, etc.)
  ///
  /// Returns a formatted itinerary string or throws an exception
  static Future<String> generateItinerary({
    required String destination,
    required String duration,
    required String travelStyle,
    required String budget,
    List<String> interests = const [],
    String companions = '',
  }) async {
    debugPrint('AIService.generateItinerary: using dummy local data');

    final interestsText =
        interests.isEmpty ? 'general sightseeing' : interests.join(', ');

    final companionsText =
        companions.trim().isEmpty ? 'Solo traveler' : companions.trim();

    return '''
# Trip to $destination

## Overview
A $duration-day ${travelStyle.toLowerCase()} trip on a $budget budget.
Interests: $interestsText
Companions: $companionsText

---
### Day 1 – Arrival & First Impressions
- Arrive in $destination and check into your hotel.
- Take an easy walk around the neighborhood to get a feel for the area.
- Enjoy a relaxed dinner at a nearby restaurant and plan the next few days.

### Day 2 – Highlights & Must-See Spots
- Visit a couple of iconic landmarks in the morning.
- Explore a popular district in the afternoon with cafes and local shops.
- Find a nice viewpoint in the evening for sunset photos.

### Day 3 – Deeper Exploration
- Spend the morning at a museum or cultural site.
- Try a recommended local restaurant for lunch.
- Evening free time for nightlife or a quiet walk depending on your style.

This is dummy text generated locally (no real AI).
''';
  }
  
  /// Generate a narrative travel journal entry using Gemini AI
  Future<String> _generateJournalEntryInternal({
    required String notes,
    String? destination,
  }) async {
    debugPrint('AIService._generateJournalEntryInternal: using dummy local data');

    final dest = destination == null || destination.trim().isEmpty
        ? 'this place'
        : destination.trim();

    return '''
I spent the day exploring $dest.

I started with some loose notes:
$notes

Looking back, a few moments really stood out to me – the small details, the people I met, and the feeling of being away from my usual routine. It reminded me why I enjoy traveling and capturing these memories in a journal.

This is a dummy journal entry generated locally (no real AI).
''';
  }
  
  /// Public static wrapper for journal generation (used by AIJournalModal)
  static Future<String> generateJournalEntry({
    required String notes,
    String? destination,
  }) {
    final service = AIService();
    return service._generateJournalEntryInternal(
      notes: notes,
      destination: destination,
    );
  }
}
