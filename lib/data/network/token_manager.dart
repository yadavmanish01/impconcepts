import 'package:get/get.dart';

class TokenManager extends GetxService {
  // Reactive Token State
  final rxToken = 'sample_bearer_jwt_token_12345'.obs;

  String? get token => rxToken.value.isEmpty ? null : rxToken.value;

  bool get hasToken => rxToken.value.isNotEmpty;

  void saveToken(String newToken) {
    rxToken.value = newToken;
  }

  void clearToken() {
    rxToken.value = '';
  }
}
