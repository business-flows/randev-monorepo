import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_ui/randev_ui.dart';
import '../../routes/app_pages.dart';

/// Admin navigation drawer
class AdminNavDrawer extends StatelessWidget {
  final int selectedIndex;

  const AdminNavDrawer({super.key, required this.selectedIndex});

  AuthService get _authService => Get.find<AuthService>();

  void _navigate(int index) {
    Get.back();
    switch (index) {
      case 0: Get.offAllNamed(Routes.dashboard); break;
      case 1: Get.toNamed(Routes.businesses); break;
      case 2: Get.toNamed(Routes.users); break;
      case 3: Get.toNamed(Routes.moderation); break;
      case 4: Get.toNamed(Routes.analytics); break;
      case 5: Get.toNamed(Routes.settings); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(icon: Icons.dashboard_outlined, label: 'Dashboard', route: Routes.dashboard),
      _NavItem(icon: Icons.store_outlined, label: 'Businesses', route: Routes.businesses),
      _NavItem(icon: Icons.people_outline, label: 'Users', route: Routes.users),
      _NavItem(icon: Icons.gavel_outlined, label: 'Moderation', route: Routes.moderation),
      _NavItem(icon: Icons.analytics_outlined, label: 'Analytics', route: Routes.analytics),
      _NavItem(icon: Icons.settings_outlined, label: 'Settings', route: Routes.settings),
    ];

    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Obx(() => Text(
                      _authService.currentUser.value?.fullName ?? 'Admin',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    )),
                Text(
                  'Super Admin',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Navigation items
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = index == selectedIndex;

                return ListTile(
                  leading: Icon(
                    item.icon,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade600,
                  ),
                  title: Text(
                    item.label,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade800,
                    ),
                  ),
                  selected: isSelected,
                  selectedTileColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: () => _navigate(index),
                );
              },
            ),
          ),

          // Logout
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              leading: Icon(Icons.logout, color: Colors.red.shade400),
              title: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.red.shade400,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.red.shade100),
              ),
              onTap: () {
                Get.back();
                _authService.logout();
                Get.offAllNamed(Routes.login);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;

  _NavItem({required this.icon, required this.label, required this.route});
}
