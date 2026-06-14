class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final int? age;
  final String role;
  final String? avatar;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.age,
    required this.role,
    this.avatar,
    required this.isVerified,
  });

  bool get isBroker => role == 'broker';
  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        fullName: json['full_name'] as String,
        phone: json['phone'] as String?,
        age: json['age'] as int?,
        role: json['role'] as String? ?? 'user',
        avatar: json['avatar'] as String?,
        isVerified: json['is_verified'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'age': age,
        'role': role,
        'avatar': avatar,
        'is_verified': isVerified,
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    int? age,
    String? avatar,
    bool? isVerified,
  }) =>
      UserModel(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        age: age ?? this.age,
        role: role,
        avatar: avatar ?? this.avatar,
        isVerified: isVerified ?? this.isVerified,
      );
}

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isInitialized; // true once _restoreSession() completes

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isInitialized = false,
  });

  bool get isAuthenticated => user != null;
  bool get isBroker => user?.isBroker ?? false;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isInitialized,
  }) =>
      AuthState(
        user: user ?? this.user,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        isInitialized: isInitialized ?? this.isInitialized,
      );
}
