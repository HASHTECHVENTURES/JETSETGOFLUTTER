import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import '../providers/trip_provider.dart';
import '../widgets/modals/add_expense_modal.dart';
import '../widgets/modals/split_expense_modal.dart';
import '../widgets/modals/create_trip_modal.dart';
import 'dashboard_page.dart';
import '../models/expense.dart';

class MyExpensesPage extends StatefulWidget {
  const MyExpensesPage({super.key});

  @override
  State<MyExpensesPage> createState() => _MyExpensesPageState();
}

class _MyExpensesPageState extends State<MyExpensesPage> {
  String? _selectedTripId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tripProvider = Provider.of<TripProvider>(context);
    if (_selectedTripId == null && tripProvider.trips.isNotEmpty) {
      _selectedTripId = tripProvider.trips.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context);
    final trips = tripProvider.trips;

    // Currently selected trip (for summary + list)
    var currentTrip = trips.isNotEmpty
        ? trips.firstWhere(
            (t) => t.id == _selectedTripId,
            orElse: () => trips.first,
          )
        : null;

    final currentTripExpenses = currentTrip != null
        ? expenseProvider.getExpensesForTrip(currentTrip.id)
        : <Expense>[];

    final spentForTrip = currentTrip != null
        ? expenseProvider.getSpentForTrip(currentTrip.id)
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a1a2e),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            final dashboardState =
                context.findAncestorStateOfType<DashboardPageState>();
            if (dashboardState != null) {
              dashboardState.switchToTab(0);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          'My Expenses',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      context,
                      'Scan Receipt',
                      Icons.camera_alt_outlined,
                      Colors.blue,
                      () => _scanReceipt(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionCard(
                      context,
                      'Manual Entry',
                      Icons.edit_note,
                      AppTheme.primaryPurple,
                      () => _showAddExpenseModal(context, currentTrip?.id),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Trip summary with total spent & selector
              if (currentTrip != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: currentTrip.id,
                              dropdownColor: Colors.white,
                              decoration: InputDecoration(
                                labelText: 'Trip',
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: trips
                                  .map(
                                    (trip) => DropdownMenuItem<String>(
                                      value: trip.id,
                                      child: Text(
                                        trip.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedTripId = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${spentForTrip.toStringAsFixed(2)}',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentTrip.budget > 0
                                    ? 'of \$${currentTrip.budget.toStringAsFixed(2)} budget'
                                    : 'Total spent on this trip',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Expense history for this trip',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Expense history list
              Text(
                'Expense History',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              if (currentTrip == null)
                _buildEmptyState('No trips found to add expenses.')
              else if (currentTripExpenses.isEmpty)
                _buildEmptyState(
                    'No expenses recorded for ${currentTrip.name}.')
              else
                ...currentTripExpenses.map((expense) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side:
                          BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getCategoryIcon(expense.category),
                          color: AppTheme.primaryPurple,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        expense.title,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.category,
                            style: GoogleFonts.inter(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          if (expense.isSplit && expense.splits.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              _buildSplitSubtitle(expense),
                              style: GoogleFonts.inter(
                                color: AppTheme.primaryPurple,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${expense.amount.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                              fontSize: 16,
                            ),
                          ),
                          if (expense.isSplit)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryPurple
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'SPLIT',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryPurple,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 48, color: Colors.grey.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _scanReceipt(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      // Mock processing
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt scanned! Processing...')),
      );
      // Here we would typically parse the receipt and open the add expense modal
      // For now, just open the modal
      // ignore: use_build_context_synchronously
      _showAddExpenseModal(context, null); // Pass null or derive trip ID
    }
  }

  void _showAddExpenseModal(BuildContext context, String? tripId,
      {bool startAsSplit = false}) {
    if (tripId == null) {
      _showCreateTripDialog(context);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          AddExpenseModal(tripId: tripId, startAsSplit: startAsSplit),
    );
  }

  void _showSplitExpenseModal(BuildContext context, String? tripId) {
    if (tripId == null) {
      _showCreateTripDialog(context);
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SplitExpenseModal(tripId: tripId),
    );
  }

  void _showCreateTripDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('No Trips Found'),
        content: const Text(
          'You have not created any trips yet. Create a trip to view your itinerary.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const CreateTripModal(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Create Trip'),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'dining':
      case 'food':
        return Icons.restaurant;
      case 'transport':
      case 'transportation':
        return Icons.directions_bus;
      case 'lodging':
      case 'accommodation':
        return Icons.hotel;
      case 'activities':
      case 'entertainment':
        return Icons.local_activity;
      case 'shopping':
        return Icons.shopping_bag;
      case 'flights':
        return Icons.flight;
      default:
        return Icons.category;
    }
  }

  String _buildSplitSubtitle(Expense expense) {
    final participants = expense.splits.length;
    if (participants == 0) return 'Split expense';

    final perPerson = participants > 0
        ? (expense.amount / participants)
        : expense.amount;
    return 'Split • $participants people • \$${perPerson.toStringAsFixed(2)} each';
  }
}
