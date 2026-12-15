import 'package:get/get.dart';
import 'package:importantproject/routes/routes_name.dart';
import 'package:importantproject/view/home/home_view.dart';
import 'package:importantproject/view/keys_demo/keys_demo_view.dart';
import 'package:importantproject/view/main_layout/main_layout_view.dart';
import 'package:importantproject/view/profile/profile_view.dart';
import 'package:importantproject/view_model/bindings/home_binding.dart';
import 'package:importantproject/view_model/bindings/keys_demo_binding.dart';
import 'package:importantproject/view_model/bindings/main_layout_binding.dart';
import 'package:importantproject/view_model/bindings/profile_binding.dart';

class AppRoutes {
  static List<GetPage> appRoutes() => [
        GetPage(
          name: RoutesName.mainRoute,
          page: () => const MainLayoutView(),
          binding: MainLayoutBinding(),
        ),
        GetPage(
          name: RoutesName.homeRoute,
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: RoutesName.profileRoute,
          page: () => const ProfileView(),
          binding: ProfileBinding(),
        ),
        GetPage(
          name: RoutesName.keysDemoRoute,
          page: () => const KeysDemoView(),
          binding: KeysDemoBinding(),
        ),
      ];
}
