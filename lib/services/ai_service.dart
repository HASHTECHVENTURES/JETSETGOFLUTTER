import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Service for interacting with Google Gemini AI API
class AIService {
  /// Get Gemini API key from environment variables
  static String? get _apiKey => dotenv.env['GEMINI_API_KEY'];
  
  // Available Gemini models (in order of preference):
  // 1. gemini-2.5-flash - Latest fast model (TESTED & WORKING ✅)
  // 2. gemini-1.5-flash - Fast, cost-effective, good for most tasks
  // 3. gemini-1.5-pro - More capable, better reasoning
  // 4. gemini-pro - Older but still available (fallback)
  
  static const String _defaultModel = 'gemini-2.5-flash'; // Latest and tested ✅
  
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
  /// 
  /// Returns a formatted itinerary string or throws an exception
  static Future<String> generateItinerary({
    required String destination,
    required String duration,
    required String travelStyle,
    required String budget,
    List<String> interests = const [],
  }) async {
    // Validate API key
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('Gemini API key not found. Please check your .env file.');
    }

    // Build the prompt
    final interestsText = interests.isEmpty 
        ? 'general sightseeing' 
        : interests.join(', ');
    
    final prompt = '''
Create a detailed $duration-day travel itinerary for $destination.

Travel Style: $travelStyle
Budget Level: $budget
Interests: $interestsText

Please provide:
1. A day-by-day breakdown with specific activities
2. Morning, afternoon, and evening suggestions for each day
3. Recommended restaurants or dining options
4. Must-see attractions
5. Practical tips for the destination

Format the response in a clear, readable structure with day numbers and time periods.
''';

    try {
      var url = Uri.parse(_getApiUrl());
      
      // Debug: Print API key status (first 10 chars only for security)
      debugPrint('Gemini API: Key loaded: ${_apiKey != null ? "${_apiKey!.substring(0, 10)}..." : "NOT FOUND"}');
      debugPrint('Gemini API: URL: ${url.toString().replaceAll(RegExp(r'key=[^&]+'), 'key=***')}');
      
      var response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': prompt
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          }
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      // If model not found, try fallback models
      if (response.statusCode == 404) {
        // Try gemini-pro as fallback
        debugPrint('Model not found, trying gemini-pro as fallback...');
        url = Uri.parse(_getApiUrl(model: 'gemini-pro'));
        response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text': prompt
                  }
                ]
              }
            ],
            'generationConfig': {
              'temperature': 0.7,
              'topK': 40,
              'topP': 0.95,
              'maxOutputTokens': 2048,
            }
          }),
        );
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Extract text from standard Gemini API response format
        // Structure: candidates[0].content.parts[0].text
        try {
          if (data.containsKey('candidates') && 
              data['candidates'] is List && 
              (data['candidates'] as List).isNotEmpty) {
            
            final candidates = data['candidates'] as List;
            final firstCandidate = candidates[0] as Map<String, dynamic>;
            
            if (firstCandidate.containsKey('content')) {
              final content = firstCandidate['content'] as Map<String, dynamic>;
              
              if (content.containsKey('parts') && 
                  content['parts'] is List && 
                  (content['parts'] as List).isNotEmpty) {
                
                final parts = content['parts'] as List;
                final firstPart = parts[0] as Map<String, dynamic>;
                
                if (firstPart.containsKey('text') && firstPart['text'] != null) {
                  final text = firstPart['text'] as String;
                  if (text.isNotEmpty) {
                    return text;
                  }
                }
              }
            }
          }
          
          // If we get here, the response structure is unexpected
          debugPrint('Unexpected response structure. Full response: ${response.body}');
          throw Exception('Could not extract text from Gemini API response. Please try again.');
        } catch (e) {
          if (e is Exception && e.toString().contains('Could not extract')) {
            rethrow;
          }
          // If parsing failed, provide a helpful error
          debugPrint('Error parsing response: $e');
          debugPrint('Response body: ${response.body}');
          throw Exception('Failed to parse Gemini API response. Please try again.');
        }
      } else {
        String errorMessage = 'Unknown error';
        try {
          final errorData = jsonDecode(response.body);
          errorMessage = errorData['error']?['message'] ?? 
                        errorData['error']?['status'] ?? 
                        'HTTP ${response.statusCode}';
        } catch (e) {
          errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
        }
        throw Exception('Gemini API error: $errorMessage');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to generate itinerary: ${e.toString()}');
    }
  }
}

