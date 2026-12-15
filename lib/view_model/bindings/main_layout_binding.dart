import 'package:get/get.dart';
import 'package:importantproject/view_model/bindings/home_binding.dart';
import 'package:importantproject/view_model/bindings/keys_demo_binding.dart';
import 'package:importantproject/view_model/bindings/profile_binding.dart';
import 'package:importantproject/view_model/controllers/main_layout_controller.dart';

class MainLayoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainLayoutController>(() => MainLayoutController());
    HomeBinding().dependencies();
    ProfileBinding().dependencies();
    KeysDemoBinding().dependencies();
  }
}
