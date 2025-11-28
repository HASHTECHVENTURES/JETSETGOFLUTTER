import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/expense_provider.dart';
import '../../providers/trip_provider.dart';
import '../../models/expense.dart';
import '../../models/trip.dart';

class SplitExpenseModal extends StatefulWidget {
  final String? tripId;

  const SplitExpenseModal({super.key, this.tripId});

  @override
  State<SplitExpenseModal> createState() => _SplitExpenseModalState();
}

class _SplitExpenseModalState extends State<SplitExpenseModal> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  bool _loading = false;
  final Set<String> _selectedParticipantIds = {};

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedParticipantIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one person to split with')),
      );
      return;
    }

    setState(() => _loading = true);

    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final trip = tripProvider.getTripById(widget.tripId ?? '');

    await Future.delayed(const Duration(milliseconds: 300));

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final splitCount = _selectedParticipantIds.length + 1; // +1 for "You"
    final perPerson = amount / splitCount;

    final List<ExpenseSplit> splits = [
      ExpenseSplit(
        oderId: DateTime.now().millisecondsSinceEpoch.toString(),
        participantId: 'you',
        participantName: 'You',
        amount: perPerson,
        isPaid: true,
      ),
    ];

    if (trip != null) {
      for (final participantId in _selectedParticipantIds) {
        final participant = trip.participants.firstWhere(
          (p) => p.id == participantId,
          orElse: () => TripParticipant(id: participantId, name: 'Unknown', email: ''),
        );
        splits.add(ExpenseSplit(
          oderId: '${DateTime.now().millisecondsSinceEpoch}_$participantId',
          participantId: participantId,
          participantName: participant.name,
          amount: perPerson,
          isPaid: false,
        ));
      }
    }

    final selectedNames = splits.skip(1).map((s) => s.participantName).join(', ');

    final expense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tripId: widget.tripId,
      title: 'Split with $selectedNames',
      date: DateTime.now(),
      amount: amount,
      category: 'Split',
      currency: 'USD',
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      isSplit: true,
      paidByName: 'You',
      splits: splits,
    );

    expenseProvider.addExpense(expense);

    setState(() => _loading = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Split \$${amount.toStringAsFixed(2)} among ${splits.length} people'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final trip = tripProvider.getTripById(widget.tripId ?? '');
    final participants = trip?.participants ?? [];

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final splitCount = _selectedParticipantIds.length + 1;
    final perPerson = amount > 0 && splitCount > 0 ? amount / splitCount : 0.0;

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Split Expense',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Split with trip participants',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 24),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          // Form
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // Select participants
                  Text(
                    'Select people to split with',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (participants.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.orange.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No participants in this trip. Add participants from Trip Details.',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: participants.map((p) {
                        final isSelected = _selectedParticipantIds.contains(p.id);
                        return FilterChip(
                          label: Text(p.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedParticipantIds.add(p.id);
                              } else {
                                _selectedParticipantIds.remove(p.id);
                              }
                            });
                          },
                          avatar: CircleAvatar(
                            backgroundColor: isSelected
                                ? AppTheme.primaryPurple
                                : Colors.grey.shade300,
                            child: Text(
                              p.name[0].toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white : Colors.grey.shade700,
                              ),
                            ),
                          ),
                          selectedColor: AppTheme.primaryPurple.withValues(alpha: 0.15),
                          checkmarkColor: AppTheme.primaryPurple,
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? AppTheme.primaryPurple : AppTheme.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),

                  // Amount
                  TextFormField(
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: 'Total amount to split',
                      hintText: '0.00',
                      prefixIcon: const Icon(Icons.attach_money),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter amount';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),

                  // Per person summary
                  if (amount > 0 && _selectedParticipantIds.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.call_split, size: 18, color: AppTheme.primaryPurple),
                          const SizedBox(width: 8),
                          Text(
                            '\$${perPerson.toStringAsFixed(2)} each ($splitCount people)',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'E.g., Dinner at restaurant',
                      prefixIcon: const Icon(Icons.note_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 28),

                  // Submit button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _loading || participants.isEmpty ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Split Expense',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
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
