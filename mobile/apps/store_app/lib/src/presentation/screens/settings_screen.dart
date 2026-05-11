import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_ui/randev_ui.dart';
import 'widgets/store_nav_scaffold.dart';
import '../routes/app_pages.dart';
import 'availability_screen.dart';
import 'holiday_request_screen.dart';

/// Settings screen with profile, notifications, and logout
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  AuthService get _authService => Get.find<AuthService>();

  @override
  Widget build(BuildContext context) {
    return StoreNavScaffold(
      currentIndex: 4,
      body: Scaffold(
        appBar: AppBar(
          title: Text('Settings', style: GoogleFonts.poppins()),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile card
            _buildProfileCard(),
            const SizedBox(height: 24),

            // My Schedule
            _buildSection('Schedule', [
              _buildMenuItem(
                icon: Icons.schedule,
                title: 'Working Hours',
                subtitle: 'Set your availability',
                onTap: () => Get.to(() => const AvailabilityScreen()),
              ),
              _buildMenuItem(
                icon: Icons.beach_access_outlined,
                title: 'Time Off',
                subtitle: 'Request holiday / leave',
                onTap: () => Get.to(() => const HolidayRequestScreen()),
              ),
            ]),

            // Notifications
            _buildSection('Notifications', [
              _buildSwitchItem(
                icon: Icons.notifications_outlined,
                title: 'Push Notifications',
                subtitle: 'Booking alerts & reminders',
                value: true,
                onChanged: (_) {},
              ),
              _buildSwitchItem(
                icon: Icons.email_outlined,
                title: 'Email Notifications',
                subtitle: 'Daily summary emails',
                value: false,
                onChanged: (_) {},
              ),
            ]),

            // App
            _buildSection('App', [
              _buildMenuItem(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.policy_outlined,
                title: 'Privacy Policy',
                onTap: () {},
              ),
            ]),

            const SizedBox(height: 16),

            // Logout
            AppButton.danger(
              label: 'Logout',
              onPressed: _showLogoutDialog,
              isFullWidth: true,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final user = _authService.currentUser.value;

    return AppCard.elevated(
      child: Row(
        children: [
          StaffAvatar(
            name: user?.fullName ?? 'U',
            size: 64,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Staff Member',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(Get.context!).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (user?.role.name ?? 'Staff').toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(Get.context!).colorScheme.primary,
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

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        ...children,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: Colors.grey.shade700),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  Widget _buildSwitchItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: Colors.grey.shade700),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _authService.logout();
              Get.offAllNamed(Routes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(Get.context!).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
