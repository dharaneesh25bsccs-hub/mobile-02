class LocalUser {
  const LocalUser({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
  });

  final String name;
  final String email;
  final String passwordHash;
  final String passwordSalt;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        passwordSalt: json['passwordSalt'] as String,
      );

  LocalUser copyWith({
    String? name,
    String? email,
    String? passwordHash,
    String? passwordSalt,
  }) =>
      LocalUser(
        name: name ?? this.name,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
        passwordSalt: passwordSalt ?? this.passwordSalt,
      );
}
