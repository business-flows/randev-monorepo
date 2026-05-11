import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_ui/randev_ui.dart';
import 'widgets/market_nav_scaffold.dart';
import '../routes/app_pages.dart';

/// Client profile screen
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  AuthService get _authService => Get.find<AuthService>();

  @override
  Widget build(BuildContext context) {
    return MarketNavScaffold(
      currentIndex: 4,
      title: 'Profile',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile card
          _buildProfileCard(),
          const SizedBox(height: 24),

          // My Activity
          _buildSection('My Activity', [
            _buildMenuItem(
              icon: Icons.calendar_today_outlined,
              title: 'My Bookings',
              onTap: () => Get.toNamed(Routes.myBookings),
            ),
            _buildMenuItem(
              icon: Icons.favorite_outline,
              title: 'Saved Stores',
              onTap: () => Get.toNamed(Routes.favorites),
            ),
          ]),

          // Preferences
          _buildSection('Preferences', [
            _buildSwitchItem(
              icon: Icons.notifications_outlined,
              title: 'Push Notifications',
              subtitle: 'Booking reminders and updates',
              value: true,
              onChanged: (_) {},
            ),
            _buildSwitchItem(
              icon: Icons.email_outlined,
              title: 'Email Notifications',
              subtitle: 'Promotional emails and newsletters',
              value: false,
              onChanged: (_) {},
            ),
            _buildSwitchItem(
              icon: Icons.dark_mode_outlined,
              title: 'Dark Mode',
              value: false,
              onChanged: (_) {},
            ),
          ]),

          // Support
          _buildSection('Support', [
            _buildMenuItem(
              icon: Icons.help_outline,
              title: 'Help Center',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.policy_outlined,
              title: 'Privacy Policy',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'About Randev',
              subtitle: 'Version 1.0.0',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 16),

          // Logout
          AppButton.danger(
            label: 'Logout',
            onPressed: () => _showLogoutDialog(),
            isFullWidth: true,
          ),
          const SizedBox(height: 32),
        ],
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
            size: 72,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Guest User',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (user?.phone != null)
                  Text(
                    user!.phone!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey.shade500,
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
          ? Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600))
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
          ? Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600))
          : null,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Are you sure?', style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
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
