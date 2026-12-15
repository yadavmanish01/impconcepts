import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/routes/routes.dart';
import 'package:importantproject/routes/routes_name.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GetX MVVM Architecture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      initialRoute: RoutesName.mainRoute,
      getPages: AppRoutes.appRoutes(),
    );
  }
}
