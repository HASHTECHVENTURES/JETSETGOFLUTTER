import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/expense_provider.dart';
import '../../providers/trip_provider.dart';
import '../../models/expense.dart';

class AddExpenseModal extends StatefulWidget {
  final String? tripId;
  final Expense? expenseToEdit; // For editing existing expense
  final bool startAsSplit; // If true, open with split section enabled

  const AddExpenseModal({
    super.key,
    this.tripId,
    this.expenseToEdit,
    this.startAsSplit = false,
  });

  @override
  State<AddExpenseModal> createState() => _AddExpenseModalState();
}

class _AddExpenseModalState extends State<AddExpenseModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Lodging';
  String _selectedCurrency = 'USD';
  String? _selectedPaymentMethod;
  bool _loading = false;
  bool _isSplit = false;
  String? _paidByName = 'You';
  List<Map<String, dynamic>> _splitParticipants = [];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Lodging', 'icon': Icons.hotel, 'color': Colors.blue},
    {'name': 'Dining', 'icon': Icons.restaurant, 'color': Colors.orange},
    {'name': 'Flights', 'icon': Icons.flight, 'color': Colors.purple},
    {'name': 'Transport', 'icon': Icons.directions_car, 'color': Colors.green},
    {'name': 'Entertainment', 'icon': Icons.movie, 'color': Colors.pink},
    {'name': 'Shopping', 'icon': Icons.shopping_bag, 'color': Colors.teal},
    {'name': 'Activities', 'icon': Icons.sports_soccer, 'color': Colors.red},
    {'name': 'Other', 'icon': Icons.category, 'color': Colors.grey},
  ];

  final List<String> _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'CAD', 'AUD'];
  final List<String> _paymentMethods = [
    'Cash',
    'Credit Card',
    'Debit Card',
    'PayPal',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.expenseToEdit != null) {
      // Editing mode
      _titleController.text = widget.expenseToEdit!.title;
      _amountController.text = widget.expenseToEdit!.amount.toStringAsFixed(2);
      _notesController.text = widget.expenseToEdit!.notes ?? '';
      _selectedDate = widget.expenseToEdit!.date;
      _selectedCategory = widget.expenseToEdit!.category;
      _selectedCurrency = widget.expenseToEdit!.currency;
      _selectedPaymentMethod = widget.expenseToEdit!.paymentMethod;
      _isSplit = widget.expenseToEdit!.isSplit;
      _paidByName = widget.expenseToEdit!.paidByName ?? 'You';
      if (widget.expenseToEdit!.splits.isNotEmpty) {
        _splitParticipants = widget.expenseToEdit!.splits
            .map((s) => {
                  'name': s.participantName,
                  'selected': true,
                  'amount': s.amount,
                })
            .toList();
      }
    } else if (widget.startAsSplit) {
      // New expense starting in "split" mode
      _isSplit = true;
      // Default participants: You + trip participants (if any)
      final tripId = widget.tripId;
      if (tripId != null) {
        final tripProvider =
            Provider.of<TripProvider>(context, listen: false);
        final trip = tripProvider.getTripById(tripId);
        _splitParticipants = [
          {
            'name': 'You',
            'selected': true,
            'amount': 0.0,
          },
          ...trip.participants.map((p) => {
                'name': p.name,
                'selected': true,
                'amount': 0.0,
              }),
        ];
      } else {
        _splitParticipants = [
          {
            'name': 'You',
            'selected': true,
            'amount': 0.0,
          },
        ];
      }
      _paidByName = 'You';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _setQuickAmount(double amount) {
    setState(() {
      _amountController.text = amount.toStringAsFixed(2);
    });
  }

  String _getSplitSummary() {
    final selectedCount = _splitParticipants.where((p) => p['selected'] == true).length;
    if (selectedCount == 0) return 'Select participants to split with';
    
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final perPerson = amount / selectedCount;
    
    return 'Split $selectedCount ways: \$${perPerson.toStringAsFixed(2)} per person';
  }

  void _showAddParticipantDialog() {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Participant'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter participant name',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                setState(() {
                  _splitParticipants.insert(
                    _splitParticipants.length - 1,
                    {
                      'name': nameController.text.trim(),
                      'selected': true,
                      'amount': 0.0,
                    },
                  );
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  List<ExpenseSplit> _buildSplits() {
    if (!_isSplit) return [];
    
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final selectedParticipants = _splitParticipants.where((p) => p['selected'] == true).toList();
    if (selectedParticipants.isEmpty) return [];
    
    final perPerson = amount / selectedParticipants.length;
    
    return selectedParticipants.map((p) {
      return ExpenseSplit(
        oderId: DateTime.now().millisecondsSinceEpoch.toString(),
        participantId: p['name'].toString().toLowerCase().replaceAll(' ', '_'),
        participantName: p['name'] as String,
        amount: perPerson,
        isPaid: p['name'] == _paidByName,
      );
    }).toList();
  }

  Widget _buildSplitSection(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final trip = widget.tripId != null ? tripProvider.getTripById(widget.tripId!) : null;
    final participants = trip?.participants ?? [];

    // Initialize split participants from trip if empty
    if (_splitParticipants.isEmpty && participants.isNotEmpty) {
      _splitParticipants = [
        {'name': 'You', 'selected': false, 'amount': 0.0},
        ...participants.map((p) => {'name': p.name, 'selected': false, 'amount': 0.0}),
      ];
    }

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final selectedCount = _splitParticipants.where((p) => p['selected'] == true).length;
    final perPerson = selectedCount > 0 ? amount / selectedCount : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isSplit
            ? AppTheme.primaryPurple.withValues(alpha: 0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isSplit
              ? AppTheme.primaryPurple.withValues(alpha: 0.3)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.call_split,
                color: _isSplit ? AppTheme.primaryPurple : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Split Expense',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Split with trip participants',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isSplit,
                onChanged: participants.isEmpty
                    ? null
                    : (value) {
                        setState(() {
                          _isSplit = value;
                        });
                      },
                activeColor: AppTheme.primaryPurple,
              ),
            ],
          ),
          if (participants.isEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No participants in this trip. Add participants from Trip Details to split expenses.',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.orange.shade800),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_isSplit && participants.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Select people to split with:',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _splitParticipants.map((participant) {
                final isSelected = participant['selected'] as bool;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      participant['selected'] = !isSelected;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryPurple.withValues(alpha: 0.1)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryPurple : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected)
                          const Icon(Icons.check_circle, size: 16, color: AppTheme.primaryPurple)
                        else
                          Icon(Icons.circle_outlined, size: 16, color: Colors.grey.shade400),
                        const SizedBox(width: 6),
                        Text(
                          participant['name'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? AppTheme.primaryPurple : AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (selectedCount > 0 && amount > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Split $selectedCount ways: \$${perPerson.toStringAsFixed(2)} per person',
                        style: GoogleFonts.inter(fontSize: 13, color: Colors.blue.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    await Future.delayed(const Duration(milliseconds: 500));

    final amount = double.tryParse(_amountController.text) ?? 0.0;

    final expense = Expense(
      id: widget.expenseToEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      tripId: widget.tripId,
      title: _titleController.text.trim(),
      date: _selectedDate,
      amount: amount,
      category: _selectedCategory,
      currency: _selectedCurrency,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
      isSplit: _isSplit,
      paidByName: _isSplit ? _paidByName : null,
      splits: _buildSplits(),
    );

    if (widget.expenseToEdit != null) {
      provider.updateExpense(expense);
    } else {
      provider.addExpense(expense);
    }

    setState(() => _loading = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.expenseToEdit != null
              ? 'Expense updated successfully!'
              : 'Expense added successfully!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.expenseToEdit != null;
    final isSplitMode = !isEditMode && widget.startAsSplit;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isSplitMode
            ? AppTheme.primaryPurple.withValues(alpha: 0.04)
            : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditMode
                          ? 'Edit Expense'
                          : (isSplitMode ? 'Split Expense' : 'Add New Expense'),
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (isSplitMode) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Share a total cost and split it between people.',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          // Form
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Amount Section with Quick Buttons
                  Text(
                    isSplitMode ? 'Total amount to split' : 'Amount',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _amountController,
                          decoration: InputDecoration(
                            labelText:
                                isSplitMode ? 'Total amount' : 'Amount',
                            hintText:
                                isSplitMode ? 'Enter total to split' : '0.00',
                            prefixText: '\$ ',
                            prefixStyle: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter an amount';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            if (double.parse(value) <= 0) {
                              return 'Amount must be greater than 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _selectedCurrency,
                        items: _currencies.map((currency) {
                          return DropdownMenuItem(
                            value: currency,
                            child: Text(currency),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCurrency = value);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Quick Amount Buttons (only for normal manual entry)
                  if (!isSplitMode) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [10, 25, 50, 100, 200, 500].map((amount) {
                        return ActionChip(
                          label: Text('\$$amount'),
                          onPressed: () => _setQuickAmount(amount.toDouble()),
                          backgroundColor:
                              AppTheme.primaryPurple.withValues(alpha: 0.1),
                          labelStyle: GoogleFonts.inter(
                            color: AppTheme.primaryPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ] else ...[
                    const SizedBox(height: 16),
                  ],

                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense Title *',
                      hintText: 'e.g., Hotel Payment, Dinner',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Category + date + payment: make split mode visually different
                  if (!isSplitMode) ...[
                    // Full category grid for manual entry
                    Text(
                      'Category *',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final isSelected =
                            _selectedCategory == category['name'];
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category['name'] as String;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (category['color'] as Color)
                                      .withValues(alpha: 0.2)
                                  : AppTheme.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? category['color'] as Color
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  category['icon'] as IconData,
                                  color: isSelected
                                      ? category['color'] as Color
                                      : AppTheme.textSecondary,
                                  size: 24,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  category['name'] as String,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? category['color'] as Color
                                        : AppTheme.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ] else ...[
                    // Compact chip-style categories for split mode
                    Text(
                      'Split category',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        'Food & drinks',
                        'Transport',
                        'Stay',
                        'Activity',
                        'Other',
                      ].map((label) {
                        final isSelected = _selectedCategory == label;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCategory = label;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryPurple
                                      .withValues(alpha: 0.12)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryPurple
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              label,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppTheme.primaryPurple
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Date (always) + Payment Method (manual only)
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Date *',
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            ),
                          ),
                        ),
                      ),
                      if (!isSplitMode) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedPaymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Payment Method',
                            ),
                            hint: const Text('Select method'),
                            items: _paymentMethods.map((method) {
                              return DropdownMenuItem(
                                value: method,
                                child: Text(method),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedPaymentMethod = value);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: isSplitMode
                          ? 'Notes for this shared expense (optional)'
                          : 'Notes (Optional)',
                      hintText: isSplitMode
                          ? 'E.g., special details for the group...'
                          : 'Add any additional details...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Split Expense Section - shows trip participants
                  _buildSplitSection(context),
                  const SizedBox(height: 40),

                  // Action Buttons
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
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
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
                              : Text(isEditMode
                                  ? 'Update Expense'
                                  : 'Add Expense'),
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
