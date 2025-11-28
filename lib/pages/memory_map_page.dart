import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dashboard_page.dart';

class MemoryMapPage extends StatelessWidget {
  const MemoryMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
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
        title: const Text('Memory Map'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 80,
              color: AppTheme.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 20),
            const Text(
              'Memory Map Feature Coming Soon!',
              style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
