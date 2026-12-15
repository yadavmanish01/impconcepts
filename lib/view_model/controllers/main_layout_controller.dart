import 'package:get/get.dart';

class MainLayoutController extends GetxController {
  final rxCurrentIndex = 0.obs;

  void changePage(int index) {
    rxCurrentIndex.value = index;
  }
}
