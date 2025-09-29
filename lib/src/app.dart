import 'package:ayumitra/src/core/routes/app_pages.dart';
import 'package:ayumitra/src/shared/bindings/app_bindings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AyuMitra extends StatelessWidget {
  const AyuMitra({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: AppBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
