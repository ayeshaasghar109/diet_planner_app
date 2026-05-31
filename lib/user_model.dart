class UserModel {
  final int userId;
  final String username;
  final String email;
  final double height;
  final double weight;

  UserModel({
    required this.userId,
    required this.username,
    required this.email,
    required this.height,
    required this.weight,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
    );
  }
}