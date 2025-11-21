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
import '../widgets/modals/ai_planner_modal.dart';
import '../pages/profile_page.dart';
import '../pages/photos_page.dart';
import '../pages/statistics_page.dart';
import '../pages/memory_map_page.dart';
import '../pages/settings_page.dart';
import '../pages/trip_details_page.dart';
import '../pages/my_trips_page.dart';
import '../pages/home_page.dart';
import '../utils/platform_utils.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _pastTripsVisible = true;
  int _currentBottomNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tripProvider = Provider.of<TripProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    // Calculate budget from upcoming trips only (each trip has its own separate budget)
    final dynamicBudget = tripProvider.upcomingTripsBudget;
    final isDesktop = PlatformUtils.isDesktopSize(context);
    final isTablet = PlatformUtils.isTabletSize(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop && PlatformUtils.isAndroid) {
          // Handle Android back button
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            // Exit app if no route to pop
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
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
                  Color(0xFFFAFBFC),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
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
                          horizontal: isDesktop ? 80 : isTablet ? 40 : 20,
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
                            _buildSectionTitle(
                              context,
                              'Upcoming',
                              isDesktop: isDesktop,
                              onViewAll: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MyTripsPage(initialIndex: 0),
                                ),
                              ),
                            ),
                            SizedBox(height: isDesktop ? 32 : 24),
                            _buildTripCards(tripProvider.upcomingTrips, tripProvider, isDesktop),
                            SizedBox(height: isDesktop ? 64 : 56),
                            _buildSectionTitle(context, 'Shared with you', isDesktop: isDesktop),
                            SizedBox(height: isDesktop ? 32 : 24),
                            _buildTripCards(tripProvider.sharedTrips, tripProvider, isDesktop),
                            SizedBox(height: isDesktop ? 64 : 56),
                            _buildSpendTracker(context, expenseProvider, tripProvider, isDesktop),
                            SizedBox(height: isDesktop ? 64 : 56),
                            _buildSectionTitle(context, 'Upcoming Expenses', isDesktop: isDesktop),
                            SizedBox(height: isDesktop ? 32 : 24),
                            _buildExpenseCards(expenseProvider.upcomingExpenses, expenseProvider),
                            SizedBox(height: isDesktop ? 64 : 56),
                            _buildSectionTitle(context, 'Expense History', isDesktop: isDesktop),
                            SizedBox(height: isDesktop ? 32 : 24),
                            _buildExpenseCards(expenseProvider.pastExpenses, expenseProvider),
                            SizedBox(height: isDesktop ? 64 : 56),
                            _buildSectionTitle(context, 'Recent activity', isDesktop: isDesktop),
                            SizedBox(height: isDesktop ? 32 : 24),
                            _buildActivityCards(),
                            if (tripProvider.pastTrips.isNotEmpty) ...[
                              SizedBox(height: isDesktop ? 64 : 56),
                              _buildPastTripsSection(context, tripProvider, isDesktop),
                            ],
                            SizedBox(height: isDesktop ? 120 : 100),
                          ],
                        ),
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
      bottomNavigationBar: PlatformUtils.isMobileSize(context)
          ? _buildBottomNavigationBar(context)
          : null,
      ),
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
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() {
            _currentBottomNavIndex = index;
          });
          _handleBottomNavTap(context, index);
        },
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
            icon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Memory',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PhotosPage()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StatisticsPage()),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MemoryMapPage()),
        );
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfilePage()),
        );
        break;
    }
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
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsPage()),
                      );
                    },
                    icon: Container(
                      width: PlatformUtils.getTouchTargetSize(context),
                      height: PlatformUtils.getTouchTargetSize(context),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.05),
                        ),
                      ),
                      child: const Icon(Icons.settings),
                    ),
                  ),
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
          Icon(Icons.wb_sunny, size: 16, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Text(
            'Welcome back to your travel dashboard',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainHeadline(bool isDesktop) {
    final fontSize = isDesktop ? 56.0 : 36.0;
    return Row(
      children: [
        Text(
          'Your Journey ',
          style: GoogleFonts.inter(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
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
          onTap: () {},
          isDesktop: isDesktop,
        ),
        _buildQuickActionCard(
          icon: Icons.person_add,
          label: 'Invite',
          onTap: () {},
          isDesktop: isDesktop,
        ),
      ],
    );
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

  Widget _buildSectionTitle(BuildContext context, String title, {bool isDesktop = false, VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: isDesktop ? 28 : 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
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

  Widget _buildTripCards(List trips, TripProvider provider, bool isDesktop) {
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
                color: AppTheme.textSecondary.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No trips yet',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create your first trip to get started',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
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
                            color: AppTheme.primaryPurple.withValues(alpha: 0.3),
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
                          color: AppTheme.textPrimary,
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
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${DateFormat('MMM d', 'en_US').format(trip.startDate)} - ${DateFormat('MMM d, yyyy', 'en_US').format(trip.endDate)}',
                              style: GoogleFonts.inter(
                                fontSize: isDesktop ? 15 : 14,
                                color: AppTheme.textSecondary,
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
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                trip.location!,
                                style: GoogleFonts.inter(
                                  fontSize: isDesktop ? 15 : 14,
                                  color: AppTheme.textSecondary,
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

  Widget _buildSpendTracker(BuildContext context, ExpenseProvider provider, TripProvider tripProvider, bool isDesktop) {
    // Calculate budget from upcoming trips only (not past trips)
    final dynamicBudget = tripProvider.upcomingTripsBudget;
    
    // Calculate expenses only from upcoming trips
    final upcomingTripIds = tripProvider.upcomingTrips.map((t) => t.id).toSet();
    final upcomingTripsExpenses = provider.expenses
        .where((e) => e.tripId != null && upcomingTripIds.contains(e.tripId))
        .toList();
    final upcomingTripsSpent = upcomingTripsExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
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
                    fontSize: isDesktop ? 28 : 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Upcoming Trips Only',
                  style: GoogleFonts.inter(
                    fontSize: isDesktop ? 16 : 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () => _showAddExpenseModal(context, provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                foregroundColor: AppTheme.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Colors.black.withValues(alpha: 0.06),
                  ),
                ),
              ),
              child: const Text('+ Add Expense'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildSpendingCard(
                'Budget', 
                '\$${(dynamicBudget.isNaN || dynamicBudget.isInfinite) ? 0.0 : dynamicBudget.toStringAsFixed(2)}', 
                isDesktop
              ),
            ),
            SizedBox(width: isDesktop ? 20 : 6),
            Expanded(
              child: _buildSpendingCard(
                'Spent', 
                '\$${(upcomingTripsSpent.isNaN || upcomingTripsSpent.isInfinite) ? 0.0 : upcomingTripsSpent.toStringAsFixed(2)}', 
                isDesktop
              ),
            ),
            SizedBox(width: isDesktop ? 20 : 6),
            Expanded(
              child: _buildSpendingCard(
                'Remaining', 
                '\$${((dynamicBudget - upcomingTripsSpent).isNaN || (dynamicBudget - upcomingTripsSpent).isInfinite) ? dynamicBudget.toStringAsFixed(2) : (dynamicBudget - upcomingTripsSpent).toStringAsFixed(2)}', 
                isDesktop
              ),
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
                    : ((upcomingTripsSpent / dynamicBudget) * 100).clamp(0.0, 100.0) / 100,
                  minHeight: 10,
                  backgroundColor: Colors.black.withValues(alpha: 0.06),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryPurple),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${dynamicBudget <= 0 ? 0.0 : ((upcomingTripsSpent / dynamicBudget) * 100).clamp(0.0, 100.0).toStringAsFixed(0)}%',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          'Recent Expenses',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        provider.recentExpenses.isEmpty
            ? Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ),
                child: Center(
                  child: Text(
                    'No recent expenses',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              )
            : Column(
                children: provider.recentExpenses.map((expense) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        expense.title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '\$${expense.amount.toStringAsFixed(2)}',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
      ],
    );
  }

  Widget _buildSpendingCard(String label, String amount, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 10,
        vertical: isDesktop ? 32 : 16,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: isDesktop ? 13 : 9,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final fontSize = isDesktop ? 40.0 : (maxWidth < 100 ? 16.0 : 18.0);
              return SizedBox(
                width: double.infinity,
                child: Text(
                  amount,
                  style: GoogleFonts.inter(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.02,
                    height: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCards(List<Expense> expenses, ExpenseProvider provider) {
    if (expenses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.receipt_long, size: 48, color: AppTheme.textSecondary.withOpacity(0.3)),
              const SizedBox(height: 12),
              Text(
                'No expenses found',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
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
                    // Category Icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: categoryData['color'].withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        categoryData['icon'],
                        color: categoryData['color'],
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Expense Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 12, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                DateFormat('MMM d, yyyy').format(expense.date),
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              if (expense.paymentMethod != null) ...[
                                const SizedBox(width: 12),
                                Icon(Icons.payment, size: 12, color: AppTheme.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  expense.paymentMethod!,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              expense.notes!,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Amount and Actions
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${expense.currency} \$${expense.amount.toStringAsFixed(2)}',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              color: AppTheme.primaryPurple,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Navigator.pop(context);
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
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: Colors.red,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Expense'),
                                    content: Text('Are you sure you want to delete "${expense.title}"?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          provider.removeExpense(expense.id);
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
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
    return categoryMap[category] ?? {'icon': Icons.category, 'color': Colors.grey};
  }

  Widget _buildActivityCards() {
    // Activity cards will be populated when real activities are added
    // For now, show empty state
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
              Icons.history,
              size: 64,
              color: AppTheme.textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No recent activity',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your activity will appear here',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPastTripsSection(BuildContext context, TripProvider provider, bool isDesktop) {
    // Only show section if there are past trips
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
              'Past trips',
              style: GoogleFonts.inter(
                fontSize: isDesktop ? 28 : 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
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
                    _pastTripsVisible ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 16,
                  ),
                  label: Text(_pastTripsVisible ? 'Hide' : 'Show'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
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

  Future<void> _showCreateTripModal(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateTripModal(),
    );

    if (result != null && result is Trip && mounted) {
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


  void _showHelpModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Text(
          'Welcome to JETSET!\n\nGet started by clicking "Start Your Journey" to access your dashboard. Use the quick actions to create trips, plan with AI, and manage your travels.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

