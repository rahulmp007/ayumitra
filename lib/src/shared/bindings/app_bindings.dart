import 'package:ayumitra/src/core/network/api_client.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FlutterSecureStorage>(() => FlutterSecureStorage(),fenix: true);
    Get.lazyPut<ApiClient>(() => ApiClient());
  }
}
