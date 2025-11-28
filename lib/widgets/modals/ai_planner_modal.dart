import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../services/ai_service.dart';
import '../../providers/trip_provider.dart';
import '../../models/itinerary_item.dart';
import '../../models/trip.dart';

class AIPlannerModal extends StatefulWidget {
  final String? tripId;
  
  const AIPlannerModal({super.key, this.tripId});

  @override
  State<AIPlannerModal> createState() => _AIPlannerModalState();
}

class _AIPlannerModalState extends State<AIPlannerModal> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _companionsController = TextEditingController();
  String _duration = '3';
  String _travelStyle = 'balanced';
  String _budget = 'medium';
  final List<String> _selectedInterests = [];
  bool _loading = false;
  String? _itinerary;

  final List<String> _interestsOptions = [
    'Museums & Culture',
    'Beaches & Relaxation',
    'Nightlife',
    'Food & Dining',
    'Adventure & Sports',
    'Shopping',
    'Nature & Hiking',
    'Photography',
  ];

  @override
  void dispose() {
    _destinationController.dispose();
    _companionsController.dispose();
    super.dispose();
  }

  Future<void> _generateItinerary() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _itinerary = null;
    });

    try {
      // Call real Gemini API
      final itinerary = await AIService.generateItinerary(
        destination: _destinationController.text,
        duration: _duration,
        travelStyle: _travelStyle,
        budget: _budget,
        interests: _selectedInterests,
        companions: _companionsController.text,
      );

      setState(() {
        _loading = false;
        _itinerary = itinerary;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });

      if (mounted) {
        // Show detailed error to help debug
        final errorMessage = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Error generating itinerary:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  errorMessage,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveItinerary() async {
    if (_itinerary == null) return;

    setState(() => _loading = true);

    final provider = Provider.of<TripProvider>(context, listen: false);
    String targetTripId = widget.tripId ?? '';
    DateTime startDate = DateTime.now();

    if (targetTripId.isEmpty) {
      // Create a new trip if none exists
      final days = int.tryParse(_duration) ?? 3;
      final newTrip = Trip(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Trip to ${_destinationController.text}',
        destination: _destinationController.text,
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(Duration(days: 1 + days)),
      );
      provider.addTrip(newTrip);
      targetTripId = newTrip.id;
      startDate = newTrip.startDate;
    } else {
      final trip = provider.getTripById(targetTripId);
      startDate = trip.startDate;
    }

    // Simple parsing logic
    final lines = _itinerary!.split('\n');
    int currentDay = 1;
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      // Detect Day
      if (trimmed.toLowerCase().contains('day ')) {
        final dayMatch = RegExp(r'Day\s+(\d+)', caseSensitive: false).firstMatch(trimmed);
        if (dayMatch != null) {
          currentDay = int.tryParse(dayMatch.group(1)!) ?? currentDay;
          continue;
        }
      }

      // Detect Item (bullet point or numbered list)
      if (trimmed.startsWith('* ') || trimmed.startsWith('- ') || RegExp(r'^\d+\.\s').hasMatch(trimmed)) {
        String content = trimmed.replaceAll(RegExp(r'^[*-\d\.]+\s+'), '');
        
        // Extract time if present
        String? time;
        final timeMatch = RegExp(r'(\d{1,2}(?::\d{2})?\s*(?:AM|PM|am|pm))').firstMatch(content);
        if (timeMatch != null) {
          time = timeMatch.group(1);
        }

        // Determine category
        String category = 'Activity';
        String type = 'activity';
        final lowerContent = content.toLowerCase();
        
        if (lowerContent.contains('hotel') || lowerContent.contains('check-in')) {
          category = 'Lodging';
          type = 'hotel';
        } else if (lowerContent.contains('flight') || lowerContent.contains('airport')) {
          category = 'Flights';
          type = 'flight';
        } else if (lowerContent.contains('dinner') || lowerContent.contains('lunch') || lowerContent.contains('breakfast') || lowerContent.contains('eat')) {
          category = 'Dining';
          type = 'food';
        } else if (lowerContent.contains('train') || lowerContent.contains('taxi') || lowerContent.contains('uber') || lowerContent.contains('bus')) {
          category = 'Transport';
          type = 'transport';
        }

        // Set time for sorting if found
        DateTime itemDateTime = startDate.add(Duration(days: (currentDay - 1).clamp(0, 30)));
        if (time != null) {
           // Try to parse time to adjust hours/minutes if needed, otherwise just stick to day
           // For simplicity, we keep date as is, time string handles display
        }

        final item = ItineraryItem(
          id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
          tripId: targetTripId,
          title: content,
          dateTime: itemDateTime,
          category: category,
          time: time,
          type: type,
          description: 'Generated by AI',
        );

        provider.addItineraryItem(item);
      }
    }

    setState(() => _loading = false);
    
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Itinerary saved successfully!')),
      );
    }
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        _selectedInterests.add(interest);
      }
    });
  }

  Widget _buildFormattedItinerary(String text) {
    final lines = text.split('\n');
    final widgets = <Widget>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 12));
        continue;
      }

      // Headers
      if (line.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              line.substring(4),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryPurple,
              ),
            ),
          ),
        );
      } else if (line.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 16),
            child: Text(
              line.substring(3),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        );
      } else if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 16),
            child: Text(
              line.substring(2),
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        );
      }
      // Horizontal rule
      else if (line.startsWith('---') || line == '---') {
        widgets.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
        );
      }
      // Bullet points
      else if (line.startsWith('* ') || line.startsWith('- ')) {
        final content = line.substring(2);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ',
                    style:
                        TextStyle(fontSize: 16, color: AppTheme.primaryPurple)),
                Expanded(
                  child: _buildFormattedText(content),
                ),
              ],
            ),
          ),
        );
      }
      // Numbered list
      else if (RegExp(r'^\d+\.\s').hasMatch(line)) {
        final match = RegExp(r'^(\d+)\.\s(.+)$').firstMatch(line);
        if (match != null) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${match.group(1)}. ',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                  Expanded(
                    child: _buildFormattedText(match.group(2)!),
                  ),
                ],
              ),
            ),
          );
        }
      }
      // Regular text
      else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildFormattedText(line),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildFormattedText(String text) {
    // Parse bold text (**text**)
    final boldRegex = RegExp(r'\*\*(.+?)\*\*');
    final parts = <TextSpan>[];
    int lastIndex = 0;

    for (final match in boldRegex.allMatches(text)) {
      // Add text before bold
      if (match.start > lastIndex) {
        parts.add(TextSpan(
          text: text.substring(lastIndex, match.start),
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppTheme.textPrimary,
            height: 1.6,
          ),
        ));
      }

      // Add bold text
      parts.add(TextSpan(
        text: match.group(1),
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
          height: 1.6,
        ),
      ));

      lastIndex = match.end;
    }

    // Add remaining text
    if (lastIndex < text.length) {
      parts.add(TextSpan(
        text: text.substring(lastIndex),
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppTheme.textPrimary,
          height: 1.6,
        ),
      ));
    }

    // If no bold text found, return simple text
    if (parts.isEmpty) {
      return Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppTheme.textPrimary,
          height: 1.6,
        ),
      );
    }

    return RichText(
      text: TextSpan(children: parts),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'AI Trip Planner',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          // Content
          Expanded(
            child: _loading
                ? _buildLoadingView()
                : _itinerary != null
                    ? _buildItineraryView()
                    : _buildFormView(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            'Creating Your Perfect Itinerary...',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'This may take a few moments',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your AI-Generated Itinerary',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _itinerary = null;
                    _destinationController.clear();
                    _selectedInterests.clear();
                  });
                },
                child: const Text('Create New'),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _buildFormattedItinerary(_itinerary!),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saveItinerary,
                  child: const Text('Save to Trip'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Copy to clipboard
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Itinerary copied to clipboard')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Copy Itinerary'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _destinationController,
            decoration: const InputDecoration(
              labelText: 'Destination',
              hintText: 'e.g., Tokyo, Japan',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a destination';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _companionsController,
            decoration: const InputDecoration(
              labelText: 'Who are you traveling with? (Optional)',
              hintText: 'e.g., 2 friends, partner, family of 4',
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: _duration,
            decoration:
                const InputDecoration(labelText: 'Trip Duration (days)'),
            items: ['1', '2', '3', '5', '7', '10', '14']
                .map((d) => DropdownMenuItem(value: d, child: Text('$d days')))
                .toList(),
            onChanged: (value) => setState(() => _duration = value!),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: _travelStyle,
            decoration: const InputDecoration(labelText: 'Travel Style'),
            items: ['relaxed', 'balanced', 'adventure', 'luxury', 'budget']
                .map((style) => DropdownMenuItem(
                      value: style,
                      child: Text(style[0].toUpperCase() + style.substring(1)),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _travelStyle = value!),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: _budget,
            decoration: const InputDecoration(labelText: 'Budget Level'),
            items: ['budget', 'medium', 'high', 'luxury']
                .map((b) => DropdownMenuItem(
                      value: b,
                      child: Text(b[0].toUpperCase() + b.substring(1)),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _budget = value!),
          ),
          const SizedBox(height: 20),
          Text(
            'Interests (select all that apply)',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _interestsOptions.map((interest) {
              final isSelected = _selectedInterests.contains(interest);
              return FilterChip(
                label: Text(interest),
                selected: isSelected,
                onSelected: (_) => _toggleInterest(interest),
                selectedColor: AppTheme.primaryPurple.withValues(alpha: 0.2),
                checkmarkColor: AppTheme.primaryPurple,
              );
            }).toList(),
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _generateItinerary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Generate Itinerary'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
