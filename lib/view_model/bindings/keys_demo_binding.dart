import 'package:get/get.dart';
import 'package:importantproject/view_model/controllers/keys_demo_controller.dart';

class KeysDemoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KeysDemoController>(() => KeysDemoController());
  }
}
