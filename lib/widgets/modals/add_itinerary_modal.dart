import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/trip_provider.dart';
import '../../models/itinerary_item.dart';

class AddItineraryModal extends StatefulWidget {
  final String tripId;

  const AddItineraryModal({super.key, required this.tripId});

  @override
  State<AddItineraryModal> createState() => _AddItineraryModalState();
}

class _AddItineraryModalState extends State<AddItineraryModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  DateTime? _tripStartDate;
  DateTime? _tripEndDate;
  bool _loading = false;
  bool _addAnother = false;
  String _selectedCategory = 'Activity';
  String _selectedType = 'activity';

  final List<Map<String, dynamic>> _itineraryTypes = [
    {'value': 'flight', 'label': 'Flight', 'icon': Icons.flight},
    {'value': 'hotel', 'label': 'Hotel', 'icon': Icons.hotel},
    {'value': 'transport', 'label': 'Transport', 'icon': Icons.directions_car},
    {'value': 'food', 'label': 'Food & Dining', 'icon': Icons.restaurant},
    {'value': 'activity', 'label': 'Activity', 'icon': Icons.local_activity},
    {'value': 'sightseeing', 'label': 'Sightseeing', 'icon': Icons.photo_camera},
    {'value': 'shopping', 'label': 'Shopping', 'icon': Icons.shopping_bag},
    {'value': 'other', 'label': 'Other', 'icon': Icons.more_horiz},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tripStartDate == null) {
      _loadTripDates();
    }
  }

  void _loadTripDates() {
    final provider = Provider.of<TripProvider>(context, listen: false);
    final trip = provider.getTripById(widget.tripId);
    if (trip != null) {
      setState(() {
        _tripStartDate = trip.startDate;
        _tripEndDate = trip.endDate;
        _selectedDate = trip.startDate; // Pre-fill with trip start date
      });
    } else {
      setState(() {
        _selectedDate = DateTime.now();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? _tripStartDate ?? DateTime.now(),
      firstDate: _tripStartDate ?? DateTime(2020),
      lastDate: _tripEndDate ?? DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _timeController.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _submit({bool addAnother = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date')),
      );
      return;
    }

    setState(() => _loading = true);

    final provider = Provider.of<TripProvider>(context, listen: false);

    await Future.delayed(const Duration(milliseconds: 500));

    if (_selectedDate == null) {
      setState(() => _loading = false);
      return;
    }

    // Combine selected date with optional time (defaults to 09:00 if no time set)
    final baseDate = _selectedDate!;
    TimeOfDay timeOfDay;
    if (_timeController.text.isNotEmpty) {
      final parts = _timeController.text.split(':');
      final hour = int.tryParse(parts[0]) ?? 9;
      final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      timeOfDay = TimeOfDay(hour: hour, minute: minute);
    } else {
      timeOfDay = const TimeOfDay(hour: 9, minute: 0);
    }
    final dateTime = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      timeOfDay.hour,
      timeOfDay.minute,
    );

    final newItem = ItineraryItem(
      id: DateTime.now().toString(),
      tripId: widget.tripId,
      title: _titleController.text,
      description: _descriptionController.text,
      dateTime: dateTime,
      location: _locationController.text,
      category: _selectedCategory,
      type: _selectedType,
      time: _timeController.text.isNotEmpty ? _timeController.text : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    provider.addItineraryItem(newItem);
    if (!mounted) return;

    setState(() => _loading = false);

    if (!addAnother) {
      Navigator.of(context).pop();
    } else {
      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _notesController.clear();
      _timeController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item added. You can add another.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Itinerary Item',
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
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Activity Title *',
                      hintText: 'e.g., Visit Colosseum',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      hintText: 'Add details about this activity...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date *',
                        suffixIcon: const Icon(Icons.calendar_today),
                        helperText: _tripStartDate != null &&
                                _tripEndDate != null
                            ? 'Trip: ${_tripStartDate!.day}/${_tripStartDate!.month}/${_tripStartDate!.year} - ${_tripEndDate!.day}/${_tripEndDate!.month}/${_tripEndDate!.year}'
                            : null,
                      ),
                      child: Text(
                        _selectedDate != null
                            ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                            : 'Select date',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => _selectTime(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Time (Optional)',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      child: Text(
                        _timeController.text.isEmpty
                            ? 'Select time'
                            : _timeController.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location (Optional)',
                      hintText: 'e.g., Colosseum, Rome',
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Itinerary Type Selector
                  Text(
                    'Type',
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
                    children: _itineraryTypes.map((type) {
                      final isSelected = _selectedType == type['value'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = type['value'];
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryPurple.withValues(alpha: 0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryPurple
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                type['icon'] as IconData,
                                size: 18,
                                color: isSelected
                                    ? AppTheme.primaryPurple
                                    : AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                type['label'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppTheme.primaryPurple
                                      : AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      hintText: 'Add any additional notes...',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Checkbox(
                        value: _addAnother,
                        onChanged: (value) {
                          setState(() {
                            _addAnother = value ?? false;
                          });
                        },
                      ),
                      const Text('Add another activity after this'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              _loading ? null : () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _loading
                              ? null
                              : () => _submit(addAnother: _addAnother),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryPurple,
                            foregroundColor: Colors.white,
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Text(
                                  _addAnother ? 'Add & Continue' : 'Add Item'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
