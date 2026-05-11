import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';

/// Initial dependency injection for Marketplace App
class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<RandevApiClient>(RandevApiClient(), permanent: true);
    Get.putAsync<StorageService>(() async => await StorageService().init(), permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
  }
}
