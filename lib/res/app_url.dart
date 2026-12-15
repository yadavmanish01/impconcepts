import 'dart:io';
import 'package:flutter/foundation.dart';

class AppUrl {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api';
      }
    } catch (_) {}
    return 'http://127.0.0.1:8000/api';
  }

  static String get itemsEndPoint => '$baseUrl/items';
  static String get categoriesEndPoint => '$baseUrl/categories';
  static String get profileEndPoint => '$baseUrl/profile';
  static String get updateProfileEndPoint => '$baseUrl/profile/update';
}
