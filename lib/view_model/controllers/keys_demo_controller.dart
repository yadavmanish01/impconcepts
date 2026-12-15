import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ColorItem {
  final String id;
  final String name;
  final Color color;

  ColorItem(this.id, this.name, this.color);
}

class KeysDemoController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();

  final widgetKey = GlobalKey();
  final rxMeasuredSize = 'Tap measure button'.obs;

  final rxColorItems = <ColorItem>[
    ColorItem('1', 'Red Item', Colors.red.shade200),
    ColorItem('2', 'Green Item', Colors.green.shade200),
    ColorItem('3', 'Blue Item', Colors.blue.shade200),
    ColorItem('4', 'Orange Item', Colors.orange.shade200),
  ].obs;

  final rxUniqueKey = UniqueKey().obs;

  void swapItems() {
    if (rxColorItems.length >= 2) {
      final first = rxColorItems.removeAt(0);
      rxColorItems.insert(1, first);
    }
  }

  void regenerateUniqueKey() {
    rxUniqueKey.value = UniqueKey();
  }

  void measureWidget() {
    final renderBox = widgetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final position = renderBox.localToGlobal(Offset.zero);
      rxMeasuredSize.value = 'Size: ${size.width.toInt()}x${size.height.toInt()} | Pos: (${position.dx.toInt()}, ${position.dy.toInt()})';
    } else {
      rxMeasuredSize.value = 'Could not measure widget bounds';
    }
  }

  void submitForm() {
    if (formKey.currentState?.validate() ?? false) {
      Get.snackbar(
        'Form Validated!',
        'Submitted: ${usernameController.text}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    super.onClose();
  }
}
