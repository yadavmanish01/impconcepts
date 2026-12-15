import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:importantproject/data/response/status.dart';
import 'package:importantproject/view_model/controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  void _showAvatarPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose Profile Photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.avatarOptions.length,
                  itemBuilder: (context, index) {
                    final avatarUrl = controller.avatarOptions[index];
                    return Obx(() {
                      final isSelected = controller.rxSelectedAvatarUrl.value == avatarUrl;
                      return GestureDetector(
                        onTap: () {
                          controller.selectAvatarUrl(avatarUrl);
                          Navigator.pop(context);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 35,
                            backgroundImage: NetworkImage(avatarUrl),
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Token Header'),
      ),
      body: Obx(() {
        final response = controller.rxApiResponse.value;

        if (response.status == Status.LOADING) {
          return const Center(child: CircularProgressIndicator());
        }

        if (response.status == Status.ERROR) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_person, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    response.message ?? 'Failed to load profile',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: controller.toggleTokenStatus,
                    icon: const Icon(Icons.key),
                    label: const Text('Toggle Token Header & Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final profile = response.data;
        if (profile == null) {
          return const Center(child: Text('Profile not available.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Card(
                color: controller.tokenManager.hasToken ? Colors.green.shade50 : Colors.amber.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: controller.tokenManager.hasToken ? Colors.green : Colors.amber.shade700,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        controller.tokenManager.hasToken ? Icons.verified_user : Icons.no_accounts,
                        color: controller.tokenManager.hasToken ? Colors.green : Colors.amber.shade900,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.tokenManager.hasToken ? 'Request WITH Token Header' : 'Request WITHOUT Token Header',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              controller.tokenManager.hasToken
                                  ? 'Authorization: Bearer ${controller.tokenManager.token}'
                                  : 'No Authorization header injected',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: controller.toggleTokenStatus,
                        child: Text(controller.tokenManager.hasToken ? 'Clear Token' : 'Add Token'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Obx(
                    () => CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: NetworkImage(controller.rxSelectedAvatarUrl.value),
                    ),
                  ),
                  FloatingActionButton.small(
                    heroTag: 'change_avatar_btn',
                    onPressed: () => _showAvatarPickerSheet(context),
                    child: const Icon(Icons.camera_alt, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                profile.email,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: controller.nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.bioController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Bio / Status',
                  prefixIcon: Icon(Icons.info_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: controller.rxIsSaving.value ? null : controller.saveProfile,
                  icon: controller.rxIsSaving.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(controller.rxIsSaving.value ? 'Saving...' : 'Update Profile'),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
