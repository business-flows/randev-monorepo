import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/user_management_controller.dart';
import 'widgets/admin_nav_drawer.dart';

/// User list with role filters and status toggle
class UsersScreen extends GetView<UserManagementController> {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadUsers();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Users', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _buildFilterBar(),
        ),
      ),
      drawer: const AdminNavDrawer(selectedIndex: 2),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const SkeletonList(itemCount: 8, itemHeight: 72);
        }

        if (controller.users.isEmpty) {
          return ErrorView.empty(title: 'No users found');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.users.length,
          itemBuilder: (context, index) {
            final user = controller.users[index];
            return _buildUserTile(user);
          },
        );
      }),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChipWidget(
              label: 'All',
              isActive: controller.roleFilter.isEmpty,
              onTap: () => controller.setRoleFilter(''),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Clients',
              isActive: controller.roleFilter == 'client',
              onTap: () => controller.setRoleFilter('client'),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Staff',
              isActive: controller.roleFilter == 'staff',
              onTap: () => controller.setRoleFilter('staff'),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Admins',
              isActive: controller.roleFilter == 'admin',
              onTap: () => controller.setRoleFilter('admin'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTile(User user) {
    final roleColor = switch (user.role) {
      UserRole.superAdmin => Colors.purple,
      UserRole.admin => Colors.red,
      UserRole.manager => Colors.orange,
      UserRole.staff => Colors.blue,
      UserRole.client => Colors.green,
    };

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          StaffAvatar(
            imageUrl: user.avatar,
            name: user.fullName,
            size: 44,
            isOnline: user.isActive,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user.email,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user.role.name.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: roleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: user.isActive ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      user.isActive ? 'Active' : 'Inactive',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'toggle',
                child: Text(user.isActive ? 'Deactivate' : 'Activate'),
              ),
            ],
            onSelected: (_) => controller.toggleUserActive(user.id, !user.isActive),
          ),
        ],
      ),
    );
  }
}
