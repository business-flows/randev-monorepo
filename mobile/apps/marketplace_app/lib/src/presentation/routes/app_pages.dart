import 'package:get/get.dart';

import '../bindings/marketplace_bindings.dart';
import '../screens/screens.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.splash;
  static const home = Routes.home;

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
      binding: DiscoveryBinding(),
    ),
    GetPage(
      name: Routes.search,
      page: () => const SearchScreen(),
      binding: DiscoveryBinding(),
    ),
    GetPage(
      name: Routes.storeDetail,
      page: () => const StoreDetailScreen(),
      binding: StoreBinding(),
    ),
    GetPage(
      name: Routes.serviceBooking,
      page: () => const ServiceBookingScreen(),
      binding: BookingFlowBinding(),
    ),
    GetPage(
      name: Routes.myBookings,
      page: () => const MyBookingsScreen(),
      binding: MyBookingsBinding(),
    ),
    GetPage(
      name: Routes.bookingDetail,
      page: () => const BookingDetailScreen(),
      binding: MyBookingsBinding(),
    ),
    GetPage(
      name: Routes.favorites,
      page: () => const FavoritesScreen(),
      binding: DiscoveryBinding(),
    ),
    GetPage(
      name: Routes.profile,
      page: () => const ProfileScreen(),
    ),
  ];
}

abstract class Routes {
  Routes._();

  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const search = '/search';
  static const storeDetail = '/store/:id';
  static const serviceBooking = '/booking-flow';
  static const myBookings = '/my-bookings';
  static const bookingDetail = '/my-bookings/:id';
  static const favorites = '/favorites';
  static const profile = '/profile';
}
