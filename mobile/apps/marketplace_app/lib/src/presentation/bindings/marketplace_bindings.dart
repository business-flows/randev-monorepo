import 'package:get/get.dart';
import '../controllers/controllers.dart';

// ─── Auth Binding ───────────────────────────────────────────────────

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}

// ─── Discovery Binding ──────────────────────────────────────────────

class DiscoveryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DiscoveryController>(() => DiscoveryController());
    Get.lazyPut<FavoritesController>(() => FavoritesController());
  }
}

// ─── Store Binding ──────────────────────────────────────────────────

class StoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StoreController>(() => StoreController());
  }
}

// ─── Booking Flow Binding ───────────────────────────────────────────

class BookingFlowBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookingFlowController>(() => BookingFlowController());
  }
}

// ─── My Bookings Binding ────────────────────────────────────────────

class MyBookingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyBookingsController>(() => MyBookingsController());
  }
}
