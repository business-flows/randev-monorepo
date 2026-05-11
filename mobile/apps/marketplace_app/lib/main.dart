import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:randev_core/randev_core.dart';
import 'package:randev_ui/randev_ui.dart';

import 'src/presentation/routes/app_pages.dart';
import 'src/core/bindings/initial_bindings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  runApp(const MarketplaceApp());
}

class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Randev',
      debugShowCheckedModeBanner: false,
      theme: RandevTheme.lightTheme(),
      darkTheme: RandevTheme.darkTheme(),
      themeMode: ThemeMode.system,
      initialBinding: InitialBindings(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
    );
  }
}
