import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/data/network/token_manager.dart';
import 'package:importantproject/data/response/api_response.dart';
import 'package:importantproject/model/user_profile_model.dart';
import 'package:importantproject/repository/profile_repository.dart';

class ProfileController extends GetxController {
  final ProfileRepository _profileRepo;

  ProfileController(this._profileRepo);

  final tokenManager = Get.put(TokenManager());

  final nameController = TextEditingController();
  final bioController = TextEditingController();

  final rxApiResponse = ApiResponse<UserProfileModel>.loading().obs;
  final rxIsSaving = false.obs;
  final rxSelectedAvatarUrl = ''.obs;

  final List<String> avatarOptions = [
    'https://i.pravatar.cc/300?img=11',
    'https://i.pravatar.cc/300?img=12',
    'https://i.pravatar.cc/300?img=13',
    'https://i.pravatar.cc/300?img=14',
    'https://i.pravatar.cc/300?img=15',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      rxApiResponse.value = ApiResponse.loading();
      final profile = await _profileRepo.getProfileApi(
        userToken: tokenManager.token,
      );
      nameController.text = profile.name;
      bioController.text = profile.bio;
      rxSelectedAvatarUrl.value = profile.avatarUrl;
      rxApiResponse.value = ApiResponse.completed(profile);
    } catch (e) {
      rxApiResponse.value = ApiResponse.error(e.toString());
    }
  }

  void toggleTokenStatus() {
    if (tokenManager.hasToken) {
      tokenManager.clearToken();
      Get.snackbar('Token Cleared', 'Requests sent WITHOUT Authorization Header', snackPosition: SnackPosition.BOTTOM);
    } else {
      tokenManager.saveToken('bearer_jwt_token_9999');
      Get.snackbar('Token Added', 'Requests sent WITH Authorization: Bearer token Header', snackPosition: SnackPosition.BOTTOM);
    }
    fetchProfile();
  }

  void selectAvatarUrl(String url) {
    rxSelectedAvatarUrl.value = url;
  }

  Future<void> saveProfile() async {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('Validation Error', 'Name cannot be empty', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      rxIsSaving.value = true;
      final updated = await _profileRepo.updateProfileApi(
        name: nameController.text.trim(),
        bio: bioController.text.trim(),
        userToken: tokenManager.token,
      );

      final finalProfile = updated.copyWith(avatarUrl: rxSelectedAvatarUrl.value);
      rxApiResponse.value = ApiResponse.completed(finalProfile);

      Get.snackbar(
        'Success',
        'Profile updated!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      Get.snackbar(
        'Request Exception',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      rxIsSaving.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
