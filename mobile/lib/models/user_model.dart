// This file represents a logged-in user, matching the JSON file sent by the backend
class UserModel {
  final String id;
  final String username;
  final String email;
  final String role;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });

  // Make sure the role
  bool get isAdmin => role == 'admin';

  //Create a usermodel from the recieved json file from the api
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
  );

  // Converts back to a map, later the user can be saved on the phone
  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'role': role,
  };
}