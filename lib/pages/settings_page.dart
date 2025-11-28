import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light background
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
    );
  }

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
            color: const Color(0xFFF1F3F9), // Lighter container background
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Connected Apps',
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
                label: const Text('Manage Integrations'),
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
                label: const Text('Scan Boarding Pass'),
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
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Connect airlines, booking platforms, and transportation apps for seamless travel planning',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
            textAlign: TextAlign.center,
          ),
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
          Row(
            children: [
              const Icon(Icons.settings_outlined,
                  color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              const Text(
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
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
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
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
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
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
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
