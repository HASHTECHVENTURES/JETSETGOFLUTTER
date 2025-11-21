import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/expense_provider.dart';
import 'home_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _tripReminders = true;
  bool _collaborationUpdates = true;
  bool _weatherAlerts = true;
  bool _expenseNotifications = false;
  bool _locationSharing = true;
  String _profileVisibility = 'friends';
  String _tripVisibility = 'public';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Notification Settings', Icons.notifications),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildToggleSetting(
                'Trip Reminders',
                'Get notified about upcoming trips and bookings',
                _tripReminders,
                (value) => setState(() => _tripReminders = value),
              ),
              _buildToggleSetting(
                'Collaboration Updates',
                'Notifications when someone shares or updates a trip',
                _collaborationUpdates,
                (value) => setState(() => _collaborationUpdates = value),
              ),
              _buildToggleSetting(
                'Weather Alerts',
                'Important weather updates for your destinations',
                _weatherAlerts,
                (value) => setState(() => _weatherAlerts = value),
              ),
              _buildToggleSetting(
                'Expense Notifications',
                'Updates about spending and budget alerts',
                _expenseNotifications,
                (value) => setState(() => _expenseNotifications = value),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('Privacy Settings', Icons.lock),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildDropdownSetting(
                'Profile Visibility',
                _profileVisibility,
                ['public', 'friends', 'private'],
                (value) => setState(() => _profileVisibility = value!),
              ),
              _buildDropdownSetting(
                'Trip Visibility',
                _tripVisibility,
                ['public', 'friends', 'private'],
                (value) => setState(() => _tripVisibility = value!),
              ),
              _buildToggleSetting(
                'Location Sharing',
                'Allow others to see your current location',
                _locationSharing,
                (value) => setState(() => _locationSharing = value),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('Travel Integrations', Icons.bolt),
            const SizedBox(height: 16),
            _buildSettingsCard([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Connect your travel apps to automatically import bookings and boarding passes.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0066CC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.flight, color: Colors.white),
                ),
                title: const Text('Delta Airlines'),
                subtitle: const Text('Auto-sync enabled'),
                trailing: const Icon(Icons.check, color: Colors.green),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF003580),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.hotel, color: Colors.white),
                ),
                title: const Text('Booking.com'),
                subtitle: const Text('Last sync: 2 hours ago'),
                trailing: const Icon(Icons.check, color: Colors.green),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.travel_explore, color: Colors.white),
                ),
                title: const Text('Expedia'),
                subtitle: const Text('Last sync: 1 day ago'),
                trailing: const Icon(Icons.check, color: Colors.green),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('Account Actions', Icons.settings),
            const SizedBox(height: 16),
            _buildSettingsCard([
              ListTile(
                title: const Text('Export My Data'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
              ListTile(
                title: Text(
                  'Deactivate Account',
                  style: GoogleFonts.inter(color: Colors.orange),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
              ListTile(
                title: Text(
                  'Delete Account',
                  style: GoogleFonts.inter(color: Colors.red),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {},
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  'Logout',
                  style: GoogleFonts.inter(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _handleLogout(context),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleSetting(
    String title,
    String description,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      title: Text(title),
      subtitle: Text(description),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryPurple,
      ),
    );
  }

  Widget _buildDropdownSetting(
    String title,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButton<String>(
        value: value,
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(option[0].toUpperCase() + option.substring(1)),
          );
        }).toList(),
        onChanged: onChanged,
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
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                (route) => false,
              );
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
}

