/// Dashboard Page
/// 
/// Main dashboard screen displaying:
/// - Spend Tracker: Budget vs actual spending with trip filter
/// - Active Trips: List of upcoming trips with quick actions
/// - Nearby Attractions: Suggested places to visit
/// - Quick Actions: Add expense, add photo, create trip
/// - Bottom Navigation: Navigate to other sections
/// 
/// Features:
/// - Pull-to-refresh for data updates
/// - Trip filtering for spend tracking
/// - Responsive layout for mobile/tablet/desktop
/// - Navigation to trip details, expenses, photos

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../providers/trip_provider.dart';
import '../providers/expense_provider.dart';
import '../models/trip.dart';
import '../models/expense.dart';
import '../widgets/modals/create_trip_modal.dart';
import '../widgets/modals/add_expense_modal.dart';
import '../widgets/modals/add_photo_modal.dart';
import '../widgets/modals/ai_planner_modal.dart';
import '../widgets/modals/ai_journal_modal.dart';
import '../pages/profile_page.dart';
import '../pages/photos_page.dart';
import '../pages/my_expenses_page.dart';
import '../pages/my_trips_page.dart';
import '../pages/home_page.dart';
import '../pages/trip_details_page.dart';
import '../utils/platform_utils.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _isSettingsVisible = false;
  bool _pastTripsVisible = false;

  final List<Widget> _pages = [
    const DashboardView(),
    const PhotosPage(),
    const MyExpensesPage(),
    const MyTripsPage(),
    const ProfilePage(),
  ];

  void switchToTab(int index) {
    setState(() {
      _selectedIndex = index;
      _isSettingsVisible = false;
    });
  }

  void _onItemTapped(int index) {
    switchToTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = PlatformUtils.isDesktopSize(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final double totalBudget = expenseProvider.totalBudget;
    final double totalSpent = expenseProvider.totalSpent;
    final tripProvider = Provider.of<TripProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && PlatformUtils.isAndroid) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppTheme.backgroundLight,
        body: Stack(
          children: [
            // Background gradient overlay (matching original CSS)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 300,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryPurple.withValues(alpha: 0.03),
                      AppTheme.primaryBlue.withValues(alpha: 0.03),
                    ],
                  ),
                ),
              ),
            ),
            // Main content
            Container(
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
              child: SafeArea(
                child: _selectedIndex == 0
                    ? _buildDashboardContent(
                        context, isDesktop, expenseProvider, tripProvider)
                    : _pages[_selectedIndex],
              ),
            ),
          ],
        ),
        bottomNavigationBar: PlatformUtils.isMobileSize(context)
            ? _buildBottomNavigationBar(context)
            : null,
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, bool isDesktop,
      ExpenseProvider expenseProvider, TripProvider tripProvider) {
    return Column(
      children: [
        _buildNavBar(context),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              // Refresh data
              await Future.delayed(const Duration(seconds: 1));
              if (mounted) {
                setState(() {});
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 80 : 20,
                vertical: isDesktop ? 40 : 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 1400 : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeBanner(),
                    SizedBox(height: isDesktop ? 32 : 28),
                    _buildMainHeadline(isDesktop),
                    SizedBox(height: isDesktop ? 40 : 32),
                    _buildQuickActions(context, isDesktop),
                    SizedBox(height: isDesktop ? 64 : 56),
                    _buildLiveTripsSection(context, tripProvider, isDesktop),
                    SizedBox(height: isDesktop ? 64 : 56),
                    _buildLiveItinerary(context, tripProvider, isDesktop),
                    SizedBox(height: isDesktop ? 64 : 56),
                    _buildSpendTracker(
                        context, expenseProvider, tripProvider, isDesktop),
                    SizedBox(height: isDesktop ? 64 : 56),
                    _buildNearbyAttractions(context, isDesktop),
                    SizedBox(height: isDesktop ? 64 : 56),
                    _buildNearbyFriends(context, isDesktop),
                    SizedBox(height: isDesktop ? 120 : 100),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryPurple,
        unselectedItemColor: AppTheme.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library),
            label: 'Photos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'My Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.luggage),
            label: 'My Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final isMobile = PlatformUtils.isMobileSize(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 80 : 20,
        vertical: isDesktop ? 20 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        border: Border(
          bottom: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const HomePage()),
                  );
                },
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppTheme.primaryPurple, AppTheme.primaryBlue],
                  ).createShader(bounds),
                  child: Text(
                    'JETSET',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  if (!isMobile)
                    ElevatedButton(
                      onPressed: () => _showCreateTripModal(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: Size(
                          PlatformUtils.getTouchTargetSize(context),
                          PlatformUtils.getTouchTargetSize(context),
                        ),
                      ),
                      child: const Text('+ New Trip'),
                    ),
                  if (!isMobile) const SizedBox(width: 16),
                ],
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 16 : 14),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : 18,
              vertical: isDesktop ? 16 : 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F9).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.06),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search trips, destinations...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryPurple.withValues(alpha: 0.08),
            AppTheme.primaryBlue.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: AppTheme.primaryPurple.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wb_sunny, size: 16, color: Colors.white70),
          const SizedBox(width: 10),
          Text(
            'Welcome back to your travel dashboard',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainHeadline(bool isDesktop) {
    final fontSize = isDesktop ? 56.0 : 28.0;
    return Wrap(
      children: [
        Text(
          'Your Journey ',
          style: GoogleFonts.inter(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.02,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppTheme.primaryPurple, AppTheme.primaryBlue],
          ).createShader(bounds),
          child: Text(
            'Awaits',
            style: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.02,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDesktop) {
    return GridView.count(
      crossAxisCount: isDesktop ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: isDesktop ? 24 : 16,
      mainAxisSpacing: isDesktop ? 24 : 16,
      childAspectRatio: isDesktop ? 1.8 : 1.5,
      children: [
        _buildQuickActionCard(
          icon: Icons.add,
          label: 'Create Trip',
          onTap: () => _showCreateTripModal(context),
          isDesktop: isDesktop,
        ),
        _buildQuickActionCard(
          icon: Icons.auto_awesome,
          label: 'AI Planner',
          onTap: () => _showAIPlannerModal(context),
          isDesktop: isDesktop,
        ),
        _buildQuickActionCard(
          icon: Icons.book,
          label: 'AI Journal',
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const AIJournalModal(),
            );
          },
          isDesktop: isDesktop,
        ),
        _buildQuickActionCard(
          icon: Icons.calendar_month,
          label: 'Itinerary',
          onTap: () => _handleItineraryAction(context),
          isDesktop: isDesktop,
        ),
      ],
    );
  }

  void _handleItineraryAction(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final upcomingTrips = tripProvider.upcomingTrips;

    if (upcomingTrips.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TripDetailsPage(trip: upcomingTrips.first),
        ),
      );
    } else if (tripProvider.pastTrips.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              TripDetailsPage(trip: tripProvider.pastTrips.first),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No Trips Found'),
          content: const Text(
              'You have not created any trips yet. Create a trip to view your itinerary.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showCreateTripModal(context);
              },
              child: const Text('Create Trip'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDesktop = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(isDesktop ? 32 : 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.9),
              AppTheme.cardBackground.withValues(alpha: 0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: isDesktop ? 36 : 28, color: AppTheme.textPrimary),
            SizedBox(height: isDesktop ? 16 : 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 16 : 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title,
      {bool isDesktop = false, VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: isDesktop ? 28 : 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.01,
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: Text(
              'View All',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryPurple,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLiveTripsSection(
      BuildContext context, TripProvider tripProvider, bool isDesktop) {
    final liveTrips = tripProvider.upcomingTrips.where((trip) {
      final now = DateTime.now();
      return trip.startDate.isBefore(now.add(const Duration(days: 1))) &&
          trip.endDate.isAfter(now.subtract(const Duration(days: 1)));
    }).toList();

    if (liveTrips.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // Filter trips that have participants to avoid empty stack errors
    final tripsWithData = liveTrips;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LIVE',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Active Trips',
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 28 : 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Column(
          children: tripsWithData.map((trip) {
            // Calculate stats dynamically
            final itineraryItems = tripProvider.getItineraryForTrip(trip.id);
            final visitedCount = itineraryItems.where((i) => i.isCompleted).length;
            final remainingCount = itineraryItems.where((i) => !i.isCompleted).length;

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TripDetailsPage(trip: trip),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF11998e).withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Background pattern
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(
                          Icons.flight_takeoff,
                          size: 140,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'In Progress',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                if (trip.participants.isNotEmpty)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ...trip.participants.take(3).map((p) {
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 4),
                                          child: CircleAvatar(
                                            radius: 12,
                                            backgroundColor: Colors.white.withValues(alpha: 0.3),
                                            child: Text(
                                              p.name[0].toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                      if (trip.participants.length > 3)
                                        CircleAvatar(
                                          radius: 12,
                                          backgroundColor: Colors.white.withValues(alpha: 0.3),
                                          child: Text(
                                            '+${trip.participants.length - 3}',
                                            style: const TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              trip.name,
                              style: GoogleFonts.inter(
                                fontSize: isDesktop ? 24 : 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  trip.destination,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildLiveTripStat(
                                  'Days Left',
                                  '${trip.daysRemaining}',
                                  Icons.calendar_today,
                                ),
                                _buildLiveTripStat(
                                  'Visited',
                                  '$visitedCount',
                                  Icons.check_circle,
                                ),
                                _buildLiveTripStat(
                                  'Remaining',
                                  '$remainingCount',
                                  Icons.place,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ),
      ],
    );
  }

  Widget _buildLiveTripStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white70),
            const SizedBox(width: 4),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildLiveItinerary(
      BuildContext context, TripProvider tripProvider, bool isDesktop) {
    final upcomingTrips = tripProvider.upcomingTrips;

    // If no upcoming trips, don't show anything
    if (upcomingTrips.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentTrip = upcomingTrips.first;
    final itineraryItems = tripProvider.getItineraryForTrip(currentTrip.id);

    // Show ALL itinerary items, sorted by date/time
    itineraryItems.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // If no itinerary items at all, don't show the section
    if (itineraryItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Live Itinerary',
          style: GoogleFonts.inter(
            fontSize: isDesktop ? 28 : 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: itineraryItems.length,
            padding: const EdgeInsets.only(right: 16),
            itemBuilder: (context, index) {
              final item = itineraryItems[index];
              // Gradient colors for different items
              final gradients = [
                [const Color(0xFF667eea), const Color(0xFF764ba2)],
                [const Color(0xFFf093fb), const Color(0xFFf5576c)],
                [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
                [const Color(0xFF43e97b), const Color(0xFF38f9d7)],
                [const Color(0xFFfa709a), const Color(0xFFfee140)],
              ];
              final gradient = gradients[index % gradients.length];

              return Container(
                width: isDesktop ? 400 : 320,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: gradient[0].withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        child: Icon(
                          _getCategoryIcon(item.category ?? 'activity'),
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${currentTrip.name} • ${item.time ?? DateFormat('h:mm a').format(item.dateTime)}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          // Remove the current item (mark as complete)
                          tripProvider.removeItineraryItem(
                              currentTrip.id, item.id);

                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('${item.title} marked as complete!'),
                              duration: const Duration(seconds: 2),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'flight':
        return Icons.flight;
      case 'hotel':
      case 'accommodation':
        return Icons.hotel;
      case 'restaurant':
      case 'dining':
        return Icons.restaurant;
      case 'activity':
      case 'tour':
        return Icons.local_activity;
      case 'transport':
        return Icons.directions_car;
      default:
        return Icons.event;
    }
  }

  Widget _buildTripCards(
      List<Trip> trips, TripProvider provider, bool isDesktop) {
    if (trips.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.flight_takeoff,
                size: 64,
                color: Colors.white.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No trips yet',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create your first trip to get started',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (isDesktop && trips.length <= 3) {
      // Use grid layout for desktop when few trips
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: trips.length > 2 ? 3 : trips.length,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: 300 / 320,
        ),
        itemCount: trips.length,
        itemBuilder: (context, index) {
          final trip = trips[index];
          return _buildTripCard(trip, provider, isDesktop);
        },
      );
    }

    return SizedBox(
      height: isDesktop ? 360 : 320,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: trips.length,
        itemBuilder: (context, index) {
          final trip = trips[index];
          return _buildTripCard(trip, provider, isDesktop);
        },
      ),
    );
  }

  Widget _buildTripCard(dynamic trip, TripProvider provider, bool isDesktop) {
    final cardWidth = isDesktop ? 340.0 : 300.0;
    final cardHeight = isDesktop ? 360.0 : 320.0;
    final imageHeight = isDesktop ? 200.0 : 180.0;
    // Calculate content height more precisely: card height - image height
    final contentHeight = cardHeight - imageHeight;
    // Account for padding: vertical padding * 2
    final verticalPadding = isDesktop ? 16.0 : 12.0;
    final availableContentHeight = contentHeight - (verticalPadding * 2);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TripDetailsPage(trip: trip),
          ),
        );
      },
      child: Container(
        width: cardWidth,
        height: cardHeight,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              // Image section - fixed height
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: trip.imageUrl ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppTheme.cardBackground,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.cardBackground,
                        child: const Icon(Icons.image_not_supported),
                      ),
                    ),
                    if (trip.isShared)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primaryPurple.withValues(alpha: 0.15),
                                AppTheme.primaryBlue.withValues(alpha: 0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color:
                                  AppTheme.primaryPurple.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            'SHARED',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryPurple,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Content section - use Expanded to fill remaining space
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 24 : 20,
                    vertical: isDesktop ? 14 : 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Title with constrained height
                      SizedBox(
                        height: availableContentHeight * 0.4,
                        child: Text(
                          trip.name,
                          style: GoogleFonts.inter(
                            fontSize: isDesktop ? 22 : 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: isDesktop ? 8 : 6),
                      // Date row
                      SizedBox(
                        height: 20,
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: isDesktop ? 16 : 14,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${DateFormat('MMM d', 'en_US').format(trip.startDate)} - ${DateFormat('MMM d, yyyy', 'en_US').format(trip.endDate)}',
                                style: GoogleFonts.inter(
                                  fontSize: isDesktop ? 15 : 14,
                                  color: Colors.white70,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (trip.location != null) ...[
                        SizedBox(height: isDesktop ? 6 : 4),
                        // Location row
                        SizedBox(
                          height: 20,
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: isDesktop ? 16 : 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  trip.location!,
                                  style: GoogleFonts.inter(
                                    fontSize: isDesktop ? 15 : 14,
                                    color: Colors.white70,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpendTracker(BuildContext context, ExpenseProvider provider,
      TripProvider tripProvider, bool isDesktop) {
    return _SpendTrackerWidget(
      expenseProvider: provider,
      tripProvider: tripProvider,
      isDesktop: isDesktop,
      onAddExpense: () => _showAddExpenseModal(context, provider),
    );
  }

  Future<void> _showPhotoUploadModal(BuildContext context) async {
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final trips = tripProvider.trips;

    if (trips.isEmpty) {
      _showCreateTripDialog(context);
      return;
    }

    await showDialog(
      context: context,
      builder: (context) {
        String? localSelectedTripId;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Trip'),
              content: DropdownButton<String>(
                value: localSelectedTripId,
                hint: const Text('Choose a trip'),
                isExpanded: true,
                items: trips
                    .map((trip) => DropdownMenuItem<String>(
                          value: trip.id,
                          child: Text(trip.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    localSelectedTripId = value;
                  });
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: localSelectedTripId == null
                        ? Colors.grey.shade300
                        : AppTheme.primaryPurple,
                    foregroundColor: localSelectedTripId == null
                        ? Colors.grey.shade500
                        : Colors.white,
                  ),
                  onPressed: localSelectedTripId == null
                      ? null
                      : () {
                          Navigator.pop(context);
                          if (localSelectedTripId != null) {
                            // Add a small delay to ensure dialog closes before bottom sheet opens
                            Future.delayed(const Duration(milliseconds: 100),
                                () {
                              if (context.mounted) {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => AddPhotoModal(
                                      tripId: localSelectedTripId!),
                                );
                              }
                            });
                          }
                        },
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        );
      },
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

  Widget _buildPastTripsSection(
      BuildContext context, TripProvider provider, bool isDesktop) {
    if (provider.pastTrips.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Past Trips',
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 28 : 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyTripsPage(initialIndex: 1),
                    ),
                  ),
                  child: Text(
                    'View History',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryPurple,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _pastTripsVisible = !_pastTripsVisible;
                    });
                  },
                  icon: Icon(
                    _pastTripsVisible
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 16,
                  ),
                  label: Text(_pastTripsVisible ? 'Hide' : 'Show'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_pastTripsVisible) ...[
          SizedBox(height: isDesktop ? 24 : 20),
          _buildTripCards(provider.pastTrips, provider, isDesktop),
        ],
      ],
    );
  }

  Widget _buildExpenseCards(List<Expense> expenses, ExpenseProvider provider) {
    if (expenses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.receipt_long,
                  size: 48, color: Colors.white.withValues(alpha: 0.3)),
              const SizedBox(height: 12),
              Text(
                'No expenses found',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: expenses.map((expense) {
        final categoryData = _getCategoryData(expense.category);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.9),
                AppTheme.cardBackground.withValues(alpha: 0.9),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddExpenseModal(
                    tripId: expense.tripId,
                    expenseToEdit: expense,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (categoryData['color'] as Color)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        categoryData['icon'] as IconData,
                        color: categoryData['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 12, color: Colors.white70),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('MMM d, yyyy').format(expense.date),
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${expense.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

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

  Future<void> _showCreateTripModal(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateTripModal(),
    );

    if (result != null && result is Trip) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TripDetailsPage(trip: result),
        ),
      );
    }
  }

  void _showAIPlannerModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AIPlannerModal(),
    );
  }

  void _showAddExpenseModal(BuildContext context, ExpenseProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseModal(),
    );
  }

  Widget _buildNearbyAttractions(BuildContext context, bool isDesktop) {
    // Mock Data
    final attractions = [
      {
        'name': 'Louvre Museum',
        'distance': '3.1 km',
        'image':
            'https://images.unsplash.com/photo-1565099824688-e93eb20fe622?q=80&w=600&auto=format&fit=crop'
      },
      {
        'name': 'Notre-Dame',
        'distance': '4.0 km',
        'image':
            'https://images.unsplash.com/photo-1478391679764-b2d8b3cd1e94?q=80&w=600&auto=format&fit=crop'
      },
      {
        'name': 'Arc de Triomphe',
        'distance': '5.2 km',
        'image':
            'https://images.unsplash.com/photo-1509439581779-6298f75bf6e5?q=80&w=600&auto=format&fit=crop'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Nearby Attractions', isDesktop: isDesktop),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: attractions.length,
            itemBuilder: (context, index) {
              final item = attractions[index];
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(item['image']!),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7)
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name']!,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        item['distance']!,
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyFriends(BuildContext context, bool isDesktop) {
    // Mock Data
    final friends = [
      {
        'name': 'Sarah',
        'location': 'Paris',
        'image': 'https://i.pravatar.cc/150?u=sarah'
      },
      {
        'name': 'Mike',
        'location': 'London',
        'image': 'https://i.pravatar.cc/150?u=mike'
      },
      {
        'name': 'Emma',
        'location': 'Berlin',
        'image': 'https://i.pravatar.cc/150?u=emma'
      },
      {
        'name': 'John',
        'location': 'Rome',
        'image': 'https://i.pravatar.cc/150?u=john'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Nearby Friends', isDesktop: isDesktop),
        const SizedBox(height: 24),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friend = friends[index];
              return Container(
                margin: const EdgeInsets.only(right: 24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(friend['image']!),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      friend['name']!,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      friend['location']!,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpendTrackerWidget extends StatefulWidget {
  final ExpenseProvider expenseProvider;
  final TripProvider tripProvider;
  final bool isDesktop;
  final VoidCallback onAddExpense;

  const _SpendTrackerWidget({
    required this.expenseProvider,
    required this.tripProvider,
    required this.isDesktop,
    required this.onAddExpense,
  });

  @override
  State<_SpendTrackerWidget> createState() => _SpendTrackerWidgetState();
}

class _SpendTrackerWidgetState extends State<_SpendTrackerWidget> {
  // Default to most recent trip, otherwise 'all'
  String? _selectedTripFilter;

  @override
  Widget build(BuildContext context) {
    // Use all trips (upcoming + past) for spend tracking
    final allTrips = List<Trip>.from(widget.tripProvider.trips);

    // Default to first trip if not set or invalid
    if (allTrips.isNotEmpty) {
      if (_selectedTripFilter == null || 
          _selectedTripFilter == 'all' ||
          !allTrips.any((t) => t.id == _selectedTripFilter)) {
        _selectedTripFilter = allTrips.first.id;
      }
    }

    // Filter trips based on current selection
    final filteredTrips = _selectedTripFilter != null
        ? allTrips.where((t) => t.id == _selectedTripFilter).toList()
        : allTrips;

    // Calculate aggregated budget and expenses across selected trips
    double dynamicBudget = 0.0;
    double totalSpent = 0.0;
    if (filteredTrips.isNotEmpty) {
      for (final trip in filteredTrips) {
        dynamicBudget += trip.budget;
        final tripExpenses =
            widget.expenseProvider.getExpensesForTrip(trip.id);
        totalSpent +=
            tripExpenses.fold(0.0, (sum, e) => sum + e.amount);
      }
    }

    final subtitleText = allTrips.isEmpty
        ? 'No trips yet'
        : (filteredTrips.isNotEmpty ? filteredTrips.first.name : allTrips.first.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Spend Tracker',
                  style: GoogleFonts.inter(
                    fontSize: widget.isDesktop ? 28 : 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitleText,
                  style: GoogleFonts.inter(
                    fontSize: widget.isDesktop ? 16 : 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            if (allTrips.isNotEmpty)
              SizedBox(
                width: 170,
                child: DropdownButtonFormField<String>(
                  value: _selectedTripFilter,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: AppTheme.primaryPurple,
                        width: 1.5,
                      ),
                    ),
                  ),
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: AppTheme.textPrimary,
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  dropdownColor: Colors.white,
                  items: allTrips.map(
                    (trip) => DropdownMenuItem<String>(
                      value: trip.id,
                      child: Text(
                        trip.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedTripFilter = value;
                    });
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (allTrips.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: _buildSpendingCard(
                    'Budget',
                    '\$${(dynamicBudget.isNaN || dynamicBudget.isInfinite) ? 0.0 : dynamicBudget.toStringAsFixed(2)}',
                    widget.isDesktop),
              ),
              SizedBox(width: widget.isDesktop ? 20 : 6),
              Expanded(
                child: _buildSpendingCard(
                    'Spent',
                    '\$${(totalSpent.isNaN || totalSpent.isInfinite) ? 0.0 : totalSpent.toStringAsFixed(2)}',
                    widget.isDesktop),
              ),
              SizedBox(width: widget.isDesktop ? 20 : 6),
              Expanded(
                child: _buildSpendingCard(
                    'Remaining',
                    '\$${((dynamicBudget - totalSpent).isNaN || (dynamicBudget - totalSpent).isInfinite) ? dynamicBudget.toStringAsFixed(2) : (dynamicBudget - totalSpent).toStringAsFixed(2)}',
                    widget.isDesktop),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (dynamicBudget <= 0)
                        ? 0.0
                        : ((totalSpent / dynamicBudget) * 100)
                                .clamp(0.0, 100.0) /
                            100,
                    minHeight: 10,
                    backgroundColor: Colors.black.withValues(alpha: 0.06),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryPurple),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${dynamicBudget <= 0 ? 0.0 : ((totalSpent / dynamicBudget) * 100).clamp(0.0, 100.0).toStringAsFixed(0)}%',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Create a trip to track expenses',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSpendingCard(String label, String amount, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 20 : 12,
        vertical: isDesktop ? 20 : 16,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.9),
            AppTheme.cardBackground.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 11 : 10,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 24 : 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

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
}

// Main content view for the dashboard
class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  bool _pastTripsVisible = false;

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context);
    final dynamicBudget = tripProvider.upcomingTripsBudget;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 40 : 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WelcomeHeader(),
                const SizedBox(height: 24),
                const QuickActionCards(),
                const SizedBox(height: 24),
                _buildMainContent(
                    context, isDesktop, expenseProvider, tripProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent(BuildContext context, bool isDesktop,
      ExpenseProvider expenseProvider, TripProvider tripProvider) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTripSection(context, 'Upcoming Trips',
                    tripProvider.upcomingTrips, tripProvider, isDesktop),
                const SizedBox(height: 24),
                _buildTripSection(context, 'Shared With You',
                    tripProvider.sharedTrips, tripProvider, isDesktop),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _buildSpendTracker(
                    context, expenseProvider, tripProvider, isDesktop),
              ],
            ),
          ),
        ],
      );
    } else {
      // Mobile layout
      return Column(
        children: [
          _buildTripSection(context, 'Upcoming Trips',
              tripProvider.upcomingTrips, tripProvider, isDesktop),
          const SizedBox(height: 24),
          _buildTripSection(context, 'Shared With You',
              tripProvider.sharedTrips, tripProvider, isDesktop),
          const SizedBox(height: 24),
          _buildSpendTracker(context, expenseProvider, tripProvider, isDesktop),
          if (tripProvider.pastTrips.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SizedBox(height: 24),
            _buildPastTripsSection(context, tripProvider, isDesktop),
          ],
        ],
      );
    }
  }

  Widget _buildTripSection(
    BuildContext context,
    String title,
    List<Trip> trips,
    TripProvider tripProvider,
    bool isDesktop,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to the full list
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTripCards(trips, tripProvider, isDesktop),
      ],
    );
  }

  Widget _buildTripCards(
      List<Trip> trips, TripProvider tripProvider, bool isDesktop) {
    if (trips.isEmpty) {
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No trips in this category yet.'),
      ));
    }
    return ListView.builder(
      itemCount: trips.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final trip = trips[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            title: Text(trip.name),
            subtitle: Text(trip.destination),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => TripDetailsPage(trip: trip),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSpendTracker(
      BuildContext context,
      ExpenseProvider expenseProvider,
      TripProvider tripProvider,
      bool isDesktop) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Spend Tracker'),
            // Add spend tracker details here
          ],
        ),
      ),
    );
  }

  Widget _buildPastTripsSection(
      BuildContext context, TripProvider tripProvider, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Past Trips',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _pastTripsVisible = !_pastTripsVisible;
                });
              },
              icon: Icon(
                _pastTripsVisible
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
              ),
              label: Text(_pastTripsVisible ? 'Hide' : 'Show'),
            ),
          ],
        ),
        if (_pastTripsVisible) ...[
          const SizedBox(height: 16),
          _buildTripCards(tripProvider.pastTrips, tripProvider, isDesktop),
        ],
      ],
    );
  }
}

void _handleLogout(BuildContext context) {
  // TODO: Implement logout logic
  Navigator.of(context).pop(); // Close settings menu
}

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, Jane!',
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SizedBox(height: 8),
        Text(
          'Here\'s a look at your travel dashboard.',
          style: TextStyle(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }
}

class QuickActionCards extends StatelessWidget {
  const QuickActionCards({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.8,
      children: [
        _QuickActionCard(
          icon: Icons.add,
          label: 'Create Trip',
          color: AppTheme.primaryPurple,
        ),
        _QuickActionCard(
          icon: Icons.auto_awesome,
          label: 'AI Planner',
          color: const Color(0xFFF59E0B),
        ),
        _QuickActionCard(
          icon: Icons.book,
          label: 'AI Journal',
          color: const Color(0xFF6C757D),
        ),
        _QuickActionCard(
          icon: Icons.group_add,
          label: 'Share Trip',
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }

  Widget _QuickActionCard({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return InkWell(
      onTap: () {
        // TODO: Implement quick action logic
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.9),
              AppTheme.cardBackground.withValues(alpha: 0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ItineraryPageView extends StatelessWidget {
  const ItineraryPageView({super.key});

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final upcomingTrips = tripProvider.upcomingTrips;

    if (upcomingTrips.isEmpty) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('Itinerary'), automaticallyImplyLeading: false),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.event_busy, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              const Text('No upcoming trips found.',
                  style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Navigate to create trip or my trips (switch tab to index 3)
                  final dashboardState =
                      context.findAncestorStateOfType<DashboardPageState>();
                  if (dashboardState != null) {
                    dashboardState.switchToTab(3);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('View My Trips'),
              ),
            ],
          ),
        ),
      );
    }

    // Show the first upcoming trip's itinerary
    return TripDetailsPage(trip: upcomingTrips.first);
  }
}
