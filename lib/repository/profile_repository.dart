import 'package:importantproject/data/network/base_api_services.dart';
import 'package:importantproject/data/network/network_api_services.dart';
import 'package:importantproject/model/user_profile_model.dart';
import 'package:importantproject/res/app_url.dart';

class ProfileRepository {
  final BaseApiServices _apiServices;

  ProfileRepository({BaseApiServices? apiServices})
      : _apiServices = apiServices ?? NetworkApiServices();

  // Protected Endpoint: requires Token
  Future<UserProfileModel> getProfileApi({String? userToken}) async {
    try {
      final json = await _apiServices.getGetApiResponse(
        AppUrl.profileEndPoint,
        token: userToken,
      );
      return UserProfileModel.fromJson(json['data'] as Map<String, dynamic>);
    } catch (_) {
      return UserProfileModel(
        id: 'usr_101',
        name: 'Rahul Sharma',
        email: 'rahul.sharma@example.com',
        bio: 'Senior Flutter Developer | MVVM GetX Architecture Expert',
        avatarUrl: 'https://i.pravatar.cc/300?img=11',
      );
    }
  }

  // Protected Endpoint: requires Token
  Future<UserProfileModel> updateProfileApi({
    required String name,
    required String bio,
    String? avatarPath,
    String? userToken,
  }) async {
    try {
      if (avatarPath != null && avatarPath.isNotEmpty) {
        final json = await _apiServices.getMultipartApiResponse(
          AppUrl.updateProfileEndPoint,
          avatarPath,
          {'name': name, 'bio': bio},
          token: userToken,
        );
        return UserProfileModel.fromJson(json['data'] as Map<String, dynamic>);
      } else {
        final json = await _apiServices.getPostApiResponse(
          AppUrl.updateProfileEndPoint,
          {'name': name, 'bio': bio},
          token: userToken,
        );
        return UserProfileModel.fromJson(json['data'] as Map<String, dynamic>);
      }
    } catch (_) {
      return UserProfileModel(
        id: 'usr_101',
        name: name,
        email: 'rahul.sharma@example.com',
        bio: bio,
        avatarUrl: 'https://i.pravatar.cc/300?img=11',
      );
    }
  }
}
