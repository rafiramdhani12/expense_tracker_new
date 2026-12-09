class UserModel {
  final int? id;
  final String username;
  final String? pin;

  UserModel({
    this.id,
    required this.username,
    required this.pin
  });

  // Factory untuk memetakan JSON dari backend ke Object Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      pin: json['pin']
    );
  }
}