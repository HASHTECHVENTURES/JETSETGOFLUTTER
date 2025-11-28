import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../providers/trip_provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../models/trip.dart';
import '../models/expense.dart';
import '../models/itinerary_item.dart';
import '../widgets/modals/add_itinerary_modal.dart';
import '../widgets/modals/add_expense_modal.dart';
import '../widgets/modals/add_photo_modal.dart';
import '../services/trip_service.dart';
import '../services/expense_service.dart';
import '../providers/photo_provider.dart';
import '../utils/platform_utils.dart';
import '../widgets/modals/ai_planner_modal.dart';

Map<String, dynamic> _getCategoryData(String category) {
  final categoryMap = {
    'Lodging': {'icon': Icons.hotel, 'color': Colors.blue},
    'Dining': {'icon': Icons.restaurant, 'color': Colors.orange},
    'Flights': {'icon': Icons.flight, 'color': Colors.purple},
    'Transport': {'icon': Icons.directions_car, 'color': Colors.green},
    'Entertainment': {'icon': Icons.movie, 'color': Colors.pink},
    'Shopping': {'icon': Icons.shopping_bag, 'color': Colors.teal},
    'Activities': {'icon': Icons.sports_soccer, 'color': Colors.red},
  };
  return categoryMap[category] ??
      {'icon': Icons.category, 'color': Colors.grey};
}

class TripDetailsPage extends StatelessWidget {
  final Trip trip;

  const TripDetailsPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = PlatformUtils.isDesktopSize(context);
    // Listen to trip provider for real-time updates
    final tripProvider = Provider.of<TripProvider>(context);
    // Get the latest version of the trip from the provider
    final currentTrip = tripProvider.getTripById(trip.id);

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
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
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(context, currentTrip),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 80 : 16,
                  vertical: 24,
                ),
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left: overview + participants + itinerary
                          Expanded(
                            flex: 2,
                            child: _buildLeftColumn(context, currentTrip),
                          ),
                          const SizedBox(width: 24),
                          // Right: expenses for this trip
                          SizedBox(
                            width: 340,
                            child: _buildRightColumn(
                                context, currentTrip, isDesktop),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLeftColumn(context, currentTrip),
                          const SizedBox(height: 24),
                          _buildRightColumn(context, currentTrip, isDesktop),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, Trip trip) {
    return SliverAppBar(
      expandedHeight: 250.0,
      floating: false,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.textPrimary,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          trip.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        background: Hero(
          tag: 'trip-image-${trip.id}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                trip.imageUrl ??
                    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1920&h=1080&fit=crop&q=80',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primaryPurple.withValues(alpha: 0.8),
                          AppTheme.primaryBlue.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 80,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primaryPurple.withValues(alpha: 0.3),
                          AppTheme.primaryBlue.withValues(alpha: 0.3),
                        ],
                      ),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.6),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
          StretchMode.fadeTitle,
        ],
      ),
    );
  }

  Widget _buildLeftColumn(BuildContext context, Trip trip) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTripOverviewCard(context, trip),
        const SizedBox(height: 24),
        _buildParticipantsSection(context, trip),
        const SizedBox(height: 24),
        _buildSectionHeader(context, 'Itinerary',
            onAdd: () => _showAddItineraryModal(context, trip)),
        const SizedBox(height: 16),
        _buildItineraryList(context, trip),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildParticipantsSection(BuildContext context, Trip trip) {
    final participants = trip.participants;
    
    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Trip Participants',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showInviteParticipantModal(context, trip),
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Invite'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (participants.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.group_outlined, color: Colors.grey.shade400),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No participants yet. Invite friends to join this trip!',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: participants.map((p) => _buildParticipantChip(context, p)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildParticipantChip(BuildContext context, TripParticipant participant) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: participant.isOwner
            ? AppTheme.primaryPurple.withValues(alpha: 0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: participant.isOwner
              ? AppTheme.primaryPurple.withValues(alpha: 0.3)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.2),
            backgroundImage: participant.avatarUrl != null
                ? NetworkImage(participant.avatarUrl!)
                : null,
            child: participant.avatarUrl == null
                ? Text(
                    participant.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryPurple,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                participant.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (participant.isOwner)
                const Text(
                  'Owner',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.primaryPurple,
                  ),
                )
              else if (participant.canEdit)
                const Text(
                  'Can edit',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showInviteParticipantModal(BuildContext context, Trip trip) {
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    bool canEdit = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Invite Participant'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Enter participant name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter email address',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: canEdit,
                    onChanged: (value) {
                      setState(() {
                        canEdit = value ?? false;
                      });
                    },
                  ),
                  const Expanded(
                    child: Text('Allow editing trip details'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty &&
                    emailController.text.trim().isNotEmpty) {
                  final provider =
                      Provider.of<TripProvider>(context, listen: false);
                  final participant = TripParticipant(
                    id: DateTime.now().toString(),
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    canEdit: canEdit,
                  );
                  provider.addParticipantToTrip(trip.id, participant);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${nameController.text} invited to trip!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Invite'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightColumn(
      BuildContext context, Trip trip, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Trip Expenses',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton.icon(
              onPressed: () => _showAddExpenseModal(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildRecentExpensesList(context),
      ],
    );
  }

  Widget _buildTripOverviewCard(BuildContext context, Trip trip) {
    final tripProvider = Provider.of<TripProvider>(context);
    final itineraryItems = tripProvider.getItineraryForTrip(trip.id);
    
    final String dateRange =
        '${DateFormat.yMMMd().format(trip.startDate)} - ${DateFormat.yMMMd().format(trip.endDate)}';
    final int totalDays = trip.totalDays;
    final int daysLeft = trip.daysRemaining;
    
    // Calculate stats dynamically from itinerary
    final int placesVisited = itineraryItems.where((i) => i.isCompleted).length;
    final int placesRemaining = itineraryItems.where((i) => !i.isCompleted).length;

    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.destination,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOverviewStat('Duration', '$totalDays Days'),
              _buildOverviewStat(
                  'Days Left', daysLeft > 0 ? '$daysLeft Days' : 'Trip Ended'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOverviewStat('Places Visited', '$placesVisited'),
              _buildOverviewStat('Places Remaining', '$placesRemaining'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
              fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title,
      {VoidCallback? onAdd}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        if (onAdd != null)
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add'),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryPurple,
            ),
          ),
      ],
    );
  }

  Widget _buildItineraryList(BuildContext context, Trip trip) {
    final tripProvider = Provider.of<TripProvider>(context);
    final itineraryItems = tripProvider.getItineraryForTrip(trip.id);

    if (itineraryItems.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.map_outlined,
        message: 'No itinerary items yet.',
        actionLabel: 'Add Itinerary Item',
        onAction: () => _showAddItineraryModal(context, trip),
      );
    }

    final groupedItems = _groupItineraryByDate(itineraryItems);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupedItems.entries.map((entry) {
        final date = entry.key;
        final items = entry.value;
        final dayNumber = date.difference(trip.startDate).inDays + 1;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryPurple, AppTheme.primaryBlue],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Day $dayNumber',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    DateFormat('EEE, MMM d, yyyy').format(date),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              onReorder: (oldIndex, newIndex) {
                if (newIndex > oldIndex) newIndex--;
                // Map day-local indices to global itinerary indices
                final allItems = tripProvider.getItineraryForTrip(trip.id);
                final indexMap = items
                    .map((e) =>
                        allItems.indexWhere((it) => it.id == e.id))
                    .toList();
                final globalOldIndex = indexMap[oldIndex];
                final globalNewIndex = indexMap[newIndex];
                tripProvider.reorderItineraryItems(
                    trip.id, globalOldIndex, globalNewIndex);
              },
              itemBuilder: (context, index) {
                final item = items[index];
                // Map this day's index back to the global itinerary index for drag handle
                final allItems = tripProvider.getItineraryForTrip(trip.id);
                final globalIndex = allItems.indexWhere((it) => it.id == item.id);
                return _ItineraryItemCard(
                  key: ValueKey(item.id),
                  item: item,
                  tripId: trip.id,
                  itemIndex: globalIndex,
                );
              },
            ),
          ],
        );
      }).toList(),
    );
  }

  Map<DateTime, List<ItineraryItem>> _groupItineraryByDate(
      List<ItineraryItem> items) {
    final Map<DateTime, List<ItineraryItem>> grouped = {};
    for (final item in items) {
      final date =
          DateTime(item.dateTime.year, item.dateTime.month, item.dateTime.day);
      if (grouped[date] == null) {
        grouped[date] = [];
      }
      grouped[date]!.add(item);
    }
    return grouped;
  }

  Widget _buildRecentExpensesList(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final recentExpenses = expenseProvider.getExpensesForTrip(trip.id);

    if (recentExpenses.isEmpty) {
      return _buildEmptyState(
        context,
        icon: Icons.receipt_long_outlined,
        message: 'No expenses recorded for this trip.',
      );
    }

    return _InfoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: recentExpenses
            .take(5)
            .map((expense) => _ExpenseListItem(expense: expense))
            .expand((widget) => [
                  widget,
                  if (widget !=
                      recentExpenses
                          .take(5)
                          .map((e) => _ExpenseListItem(expense: e))
                          .last)
                    const Divider(height: 1)
                ])
            .toList(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context,
      {required IconData icon,
      required String message,
      String? actionLabel,
      VoidCallback? onAction}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(message,
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      AppTheme.primaryPurple.withValues(alpha: 0.1),
                  foregroundColor: AppTheme.primaryPurple,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddExpenseModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddExpenseModal(tripId: trip.id),
    );
  }

  void _showAddItineraryModal(BuildContext context, Trip trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddItineraryModal(tripId: trip.id),
    );
  }

  void _showAIPlannerModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AIPlannerModal(tripId: trip.id),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _InfoCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      color: AppTheme.backgroundWhite,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20.0),
        child: child,
      ),
    );
  }
}

class _ItineraryItemCard extends StatefulWidget {
  final ItineraryItem item;
  final String tripId;
  final int itemIndex; // index within the global itinerary list

  const _ItineraryItemCard({
    super.key,
    required this.item,
    required this.tripId,
    required this.itemIndex,
  });

  @override
  State<_ItineraryItemCard> createState() => _ItineraryItemCardState();
}

class _ItineraryItemCardState extends State<_ItineraryItemCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: widget.item.isCompleted ? Colors.green.shade200 : Colors.grey.shade200, 
          width: widget.item.isCompleted ? 1.5 : 1
        ),
      ),
      color: widget.item.isCompleted ? Colors.green.shade50.withValues(alpha: 0.3) : null,
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
                    ReorderableDragStartListener(
                      index: widget.itemIndex,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.drag_indicator,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Checkbox for completion
                    Transform.scale(
                      scale: 0.9,
                      child: Checkbox(
                        value: widget.item.isCompleted,
                        onChanged: (value) {
                          tripProvider.toggleItineraryItemCompletion(
                              widget.tripId, widget.item.id);
                        },
                        activeColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      children: [
                        Text(
                          DateFormat('hh:mm').format(widget.item.dateTime),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, 
                              color: widget.item.isCompleted ? Colors.green : AppTheme.textPrimary,
                              decoration: widget.item.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        Text(
                          DateFormat('a').format(widget.item.dateTime),
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Container(
                      height: 50,
                      width: 3,
                      decoration: BoxDecoration(
                        color: widget.item.isCompleted ? Colors.green : _getTypeColor(widget.item.type),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _getTypeIcon(widget.item.type),
                                size: 16,
                                color: widget.item.isCompleted ? Colors.green : _getTypeColor(widget.item.type),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.item.title,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: widget.item.isCompleted ? Colors.grey : AppTheme.textPrimary,
                                      decoration: widget.item.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getTypeColor(widget.item.type).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              widget.item.type.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: _getTypeColor(widget.item.type),
                              ),
                            ),
                          ),
                          if (widget.item.location != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 14, color: AppTheme.textSecondary),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    widget.item.location!,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              ),
              // Expanded details section
              if (_isExpanded)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      const SizedBox(height: 8),
                      // Description
                      if (widget.item.description != null && widget.item.description!.isNotEmpty) ...[
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.item.description!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Notes
                      if (widget.item.notes != null && widget.item.notes!.isNotEmpty) ...[
                        const Text(
                          'Notes',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.note, size: 16, color: Colors.amber.shade700),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.item.notes!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.amber.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Photos
                      if (widget.item.photos.isNotEmpty) ...[
                        const Text(
                          'Photos',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.item.photos.length,
                            itemBuilder: (context, index) {
                              return Container(
                                width: 80,
                                height: 80,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: NetworkImage(widget.item.photos[index]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Location details
                      if (widget.item.location != null) ...[
                        const Text(
                          'Location Details',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.map, size: 20, color: Colors.blue.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.item.location!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  // Open maps
                                },
                                child: const Text('View Map'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              // Edit item
                            },
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Edit'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () {
                              final provider = Provider.of<TripProvider>(context, listen: false);
                              provider.removeItineraryItem(widget.tripId, widget.item.id);
                            },
                            icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                            label: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'flight':
        return Colors.blue;
      case 'hotel':
        return Colors.green;
      case 'transport':
        return Colors.orange;
      case 'food':
        return Colors.red;
      case 'activity':
        return Colors.purple;
      case 'sightseeing':
        return Colors.teal;
      case 'shopping':
        return Colors.pink;
      default:
        return AppTheme.primaryPurple;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'transport':
        return Icons.directions_car;
      case 'food':
        return Icons.restaurant;
      case 'activity':
        return Icons.local_activity;
      case 'sightseeing':
        return Icons.photo_camera;
      case 'shopping':
        return Icons.shopping_bag;
      default:
        return Icons.event;
    }
  }
}

class _ExpenseListItem extends StatelessWidget {
  final Expense expense;

  const _ExpenseListItem({required this.expense});

  @override
  Widget build(BuildContext context) {
    final expenseProvider =
        Provider.of<ExpenseProvider>(context, listen: false);
    final category = expenseProvider.categories.firstWhere(
        (c) => c.name == expense.category,
        orElse: () => expenseProvider.categories.first);

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(category.icon, color: category.color, size: 24),
      ),
      title: Text(expense.title,
          style: const TextStyle(
              fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      subtitle: Text(DateFormat.yMMMd().format(expense.date)),
      trailing: Text(
        '-\$${expense.amount.toStringAsFixed(2)}',
        style: const TextStyle(
            fontWeight: FontWeight.bold, color: Colors.red, fontSize: 16),
      ),
      onTap: () {
        // TODO: Show expense details
      },
    );
  }
}
