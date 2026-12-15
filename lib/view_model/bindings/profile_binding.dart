import 'package:get/get.dart';
import 'package:importantproject/repository/profile_repository.dart';
import 'package:importantproject/view_model/controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepository>(() => ProfileRepository());
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find<ProfileRepository>()));
  }
}
