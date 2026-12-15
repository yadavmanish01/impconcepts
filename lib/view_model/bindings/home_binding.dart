import 'package:get/get.dart';
import 'package:importantproject/repository/home_repository.dart';
import 'package:importantproject/view_model/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeRepository>(() => HomeRepository());
    Get.lazyPut<HomeController>(() => HomeController(Get.find<HomeRepository>()));
  }
}
