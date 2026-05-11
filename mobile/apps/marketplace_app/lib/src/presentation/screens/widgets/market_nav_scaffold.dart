import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../routes/app_pages.dart';

/// Main navigation scaffold for Marketplace App
class MarketNavScaffold extends StatelessWidget {
  final Widget body;
  final int currentIndex;
  final bool showAppBar;
  final String? title;

  const MarketNavScaffold({
    super.key,
    required this.body,
    required this.currentIndex,
    this.showAppBar = true,
    this.title,
  });

  void _onTap(int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0: Get.offAllNamed(Routes.home); break;
      case 1: Get.toNamed(Routes.search); break;
      case 2: Get.toNamed(Routes.myBookings); break;
      case 3: Get.toNamed(Routes.favorites); break;
      case 4: Get.toNamed(Routes.profile); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: title != null
                  ? Text(title!, style: GoogleFonts.poppins())
                  : null,
              elevation: 0,
              scrolledUnderElevation: 0,
            )
          : null,
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), activeIcon: Icon(Icons.calendar_today), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), activeIcon: Icon(Icons.favorite), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
