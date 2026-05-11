import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_ui/randev_ui.dart';
import 'widgets/admin_nav_drawer.dart';
import '../routes/app_pages.dart';

/// Admin settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  AuthService get _authService => Get.find<AuthService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      drawer: const AdminNavDrawer(selectedIndex: 5),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile
          _buildProfileCard(),
          const SizedBox(height: 24),

          // Platform
          _buildSection('Platform', [
            _buildMenuItem(
              icon: Icons.business_outlined,
              title: 'Business Settings',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.category_outlined,
              title: 'Categories',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.payments_outlined,
              title: 'Payment Settings',
              onTap: () {},
            ),
          ]),

          // Notifications
          _buildSection('Notifications', [
            _buildSwitchItem(
              icon: Icons.email_outlined,
              title: 'Email Alerts',
              subtitle: 'New business registrations',
              value: true,
              onChanged: (_) {},
            ),
            _buildSwitchItem(
              icon: Icons.report_outlined,
              title: 'Report Alerts',
              subtitle: 'User reports and flags',
              value: true,
              onChanged: (_) {},
            ),
          ]),

          // Security
          _buildSection('Security', [
            _buildMenuItem(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.security_outlined,
              title: 'Two-Factor Authentication',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 16),

          AppButton.danger(
            label: 'Logout',
            onPressed: () {
              _authService.logout();
              Get.offAllNamed(Routes.login);
            },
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
          StaffAvatar(name: user?.fullName ?? 'A', size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Admin',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(
                  user?.email ?? '',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SUPER ADMIN',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.purple,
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
            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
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
      title: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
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
      title: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600))
          : null,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
