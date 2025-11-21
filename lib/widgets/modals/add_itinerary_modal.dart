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
  DateTime? _selectedDate;
  DateTime? _tripStartDate;
  DateTime? _tripEndDate;
  bool _loading = false;
  bool _addAnother = false;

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
        _timeController.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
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

    provider.addItineraryItem(
      ItineraryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        tripId: widget.tripId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        date: _selectedDate!,
        time: _timeController.text.trim().isEmpty ? null : _timeController.text.trim(),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
      ),
    );

    setState(() => _loading = false);
    
    if (addAnother) {
      // Clear form but keep the date
      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _timeController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item added! Add another activity...')),
      );
    } else {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Itinerary item added successfully!')),
        );
      }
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
                        helperText: _tripStartDate != null && _tripEndDate != null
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
                        _timeController.text.isEmpty ? 'Select time' : _timeController.text,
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
                          onPressed: _loading ? null : () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _loading ? null : () => _submit(addAnother: _addAnother),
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
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(_addAnother ? 'Add & Continue' : 'Add Item'),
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

