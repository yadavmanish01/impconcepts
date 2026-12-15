class UserProfileModel {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String avatarUrl;

  UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.avatarUrl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      bio: json['bio'] ?? '',
      avatarUrl: json['avatar_url'] ?? 'https://i.pravatar.cc/300',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'bio': bio,
      'avatar_url': avatarUrl,
    };
  }

  UserProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? bio,
    String? avatarUrl,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
