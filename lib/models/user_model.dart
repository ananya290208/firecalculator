class AppUser {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String myWhy;
  final String avatarInitials;
  final DateTime registeredAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.bio = '',
    this.myWhy = '',
    required this.avatarInitials,
    required this.registeredAt,
  });

  static String generateId(String email) {
    final clean = email.trim().toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    return 'user_$clean';
  }

  static String computeInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? bio,
    String? myWhy,
    String? avatarInitials,
    DateTime? registeredAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      myWhy: myWhy ?? this.myWhy,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'bio': bio,
      'myWhy': myWhy,
      'avatarInitials': avatarInitials,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final email = map['email'] as String? ?? '';
    final name = map['name'] as String? ?? 'User';
    final id = map['id'] as String? ?? generateId(email);
    final initials = map['avatarInitials'] as String? ?? computeInitials(name);

    return AppUser(
      id: id,
      name: name,
      email: email,
      bio: map['bio'] as String? ?? '',
      myWhy: map['myWhy'] as String? ?? '',
      avatarInitials: initials,
      registeredAt: DateTime.tryParse(map['registeredAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
