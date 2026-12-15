import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/view/home/home_view.dart';
import 'package:importantproject/view/keys_demo/keys_demo_view.dart';
import 'package:importantproject/view/profile/profile_view.dart';
import 'package:importantproject/view_model/controllers/main_layout_controller.dart';

class MainLayoutView extends GetView<MainLayoutController> {
  const MainLayoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final screens = const [
      HomeView(),
      ProfileView(),
      KeysDemoView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.rxCurrentIndex.value,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.rxCurrentIndex.value,
          onDestinationSelected: controller.changePage,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Explore & Filter',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
            NavigationDestination(
              icon: Icon(Icons.key_outlined),
              selectedIcon: Icon(Icons.key),
              label: 'Keys Concept',
            ),
          ],
        ),
      ),
    );
  }
}
