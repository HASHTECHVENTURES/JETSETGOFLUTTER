import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import '../providers/trip_provider.dart';
import 'dashboard_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Notification Settings
  bool _tripReminders = true;
  bool _collaborationUpdates = true;
  bool _weatherAlerts = true;
  bool _expenseNotifications = false;

  // Privacy Settings
  String _profileVisibility = 'Friends Only';
  String _tripVisibility = 'Public';
  bool _locationSharing = true;

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context);

    // Stats Logic
    final totalSpent = expenseProvider.totalSpent;
    final totalTrips = tripProvider.trips.length;
    final totalDays = tripProvider.trips.fold(
        0, (sum, trip) => sum + trip.endDate.difference(trip.startDate).inDays);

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
          'Profile',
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
              // Profile Header
              _buildProfileHeader(),
              const SizedBox(height: 32),

              // My Stats Section
              _buildSectionTitle('My Stats'),
              const SizedBox(height: 16),
              _buildStatGrid(totalSpent, totalTrips, totalDays),
              const SizedBox(height: 16),
              _buildSpendingByCategory(expenseProvider),
              const SizedBox(height: 32),

              // Settings Section
              _buildSectionTitle('Settings'),
              const SizedBox(height: 16),
              _buildNotificationSettings(),
              const SizedBox(height: 24),
              _buildPrivacySettings(),
              const SizedBox(height: 24),
              _buildTravelIntegrations(),
              const SizedBox(height: 24),
              _buildAccountActions(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage('https://i.pravatar.cc/300?u=jetset'),
          ),
          const SizedBox(height: 16),
          Text(
            'Jane Doe',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Joined since 2023',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  // --- Stats Widgets ---

  Widget _buildStatGrid(double totalSpent, int totalTrips, int totalDays) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          label: 'Total Spent',
          value: '\$${totalSpent.toStringAsFixed(0)}',
          icon: Icons.monetization_on,
          color: AppTheme.primaryPurple,
        ),
        _StatCard(
          label: 'Total Trips',
          value: totalTrips.toString(),
          icon: Icons.flight_takeoff,
          color: AppTheme.primaryBlue,
        ),
        const _StatCard(
          label: 'Countries',
          value: '8',
          icon: Icons.public,
          color: Color(0xFF10B981),
        ),
        _StatCard(
          label: 'Days Traveled',
          value: totalDays.toString(),
          icon: Icons.calendar_today,
          color: Color(0xFFF59E0B),
        ),
      ],
    );
  }

  Widget _buildSpendingByCategory(ExpenseProvider expenseProvider) {
    final categorySpending = expenseProvider.categorySpending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending by Category',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: categorySpending.isEmpty
                ? const Center(child: Text('No spending data yet.'))
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: categorySpending.entries.map((entry) {
                        final category = entry.key;
                        final amount = entry.value;
                        return PieChartSectionData(
                          color: _getColorForCategory(category),
                          value: amount,
                          title: '\$${amount.toStringAsFixed(0)}',
                          radius: 50,
                          titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _getColorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'dining':
      case 'food':
        return Colors.orange;
      case 'transport':
      case 'transportation':
        return Colors.blue;
      case 'lodging':
      case 'accommodation':
        return Colors.purple;
      case 'activities':
      case 'entertainment':
        return Colors.green;
      case 'shopping':
        return Colors.pink;
      case 'flights':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  // --- Settings Widgets ---

  Widget _buildNotificationSettings() {
    return _buildSectionContainer(
      title: 'Notification Settings',
      icon: Icons.notifications_none_outlined,
      children: [
        _buildSwitchRow(
            'Trip Reminders',
            'Get notified about upcoming trips and bookings',
            _tripReminders,
            (v) => setState(() => _tripReminders = v)),
        const SizedBox(height: 20),
        _buildSwitchRow(
            'Collaboration Updates',
            'Notifications when someone shares or updates a trip',
            _collaborationUpdates,
            (v) => setState(() => _collaborationUpdates = v)),
        const SizedBox(height: 20),
        _buildSwitchRow(
            'Weather Alerts',
            'Important weather updates for your destinations',
            _weatherAlerts,
            (v) => setState(() => _weatherAlerts = v)),
        const SizedBox(height: 20),
        _buildSwitchRow(
            'Expense Notifications',
            'Updates about spending and budget alerts',
            _expenseNotifications,
            (v) => setState(() => _expenseNotifications = v)),
      ],
    );
  }

  Widget _buildPrivacySettings() {
    return _buildSectionContainer(
      title: 'Privacy Settings',
      icon: Icons.shield_outlined,
      children: [
        _buildDropdownRow(
            'Profile Visibility',
            _profileVisibility,
            ['Public', 'Friends Only', 'Private'],
            (v) => setState(() => _profileVisibility = v!)),
        const SizedBox(height: 20),
        _buildDropdownRow(
            'Trip Visibility',
            _tripVisibility,
            ['Public', 'Friends Only', 'Private'],
            (v) => setState(() => _tripVisibility = v!)),
        const SizedBox(height: 20),
        _buildSwitchRow(
            'Location Sharing',
            'Allow others to see your current location',
            _locationSharing,
            (v) => setState(() => _locationSharing = v)),
      ],
    );
  }

  Widget _buildTravelIntegrations() {
    return _buildSectionContainer(
      title: 'Travel Integrations',
      icon: Icons.link,
      subtitle:
          'Connect your travel apps to automatically import bookings and boarding passes',
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Connected Apps',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500)),
                  Text('3 of 12 connected',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 16),
              _buildConnectedAppItem('Delta Airlines', 'Auto-sync enabled',
                  Icons.flight, Colors.blue, true),
              const SizedBox(height: 12),
              _buildConnectedAppItem('Booking.com', 'Last sync: 2 hours ago',
                  Icons.hotel, Colors.blueAccent, true),
              const SizedBox(height: 12),
              _buildConnectedAppItem('Expedia', 'Last sync: 1 day ago',
                  Icons.local_offer, Colors.orange, true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Manage'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      AppTheme.primaryPurple.withValues(alpha: 0.1),
                  foregroundColor: AppTheme.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Scan Pass'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryPurple,
                  side: BorderSide(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountActions() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.settings_outlined,
                  color: AppTheme.textSecondary, size: 20),
              SizedBox(width: 8),
              Text(
                'Account Actions',
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildActionButton(
              'Export My Data', Colors.grey.shade100, AppTheme.textPrimary),
          const SizedBox(height: 12),
          _buildActionButton('Deactivate Account',
              Colors.orange.withValues(alpha: 0.1), Colors.orange.shade800),
          const SizedBox(height: 12),
          _buildActionButton(
              'Delete Account', Colors.red.withValues(alpha: 0.1), Colors.red),
        ],
      ),
    );
  }

  // --- Helpers ---

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
          ],
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchRow(
      String title, String subtitle, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
        CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primaryPurple,
        ),
      ],
    );
  }

  Widget _buildDropdownRow(String title, String value, List<String> items,
      Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: Colors.white,
              style: const TextStyle(color: AppTheme.textPrimary),
              icon: const Icon(Icons.keyboard_arrow_down,
                  color: AppTheme.textSecondary),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedAppItem(String name, String status, IconData icon,
      Color iconColor, bool isConnected) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(width: 4),
                  const Icon(Icons.check_circle, color: Colors.green, size: 14),
                ],
              ),
              Text(status,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 10)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String text, Color bgColor, Color textColor) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
