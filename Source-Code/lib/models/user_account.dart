/// Represents a registered Cleana community member.
class UserAccount {
  const UserAccount({
    required this.username,
    required this.email,
    required this.passwordDigest,
    required this.createdAt,
  });

  final String username;
  final String email;
  final String passwordDigest;
  final DateTime createdAt;

  /// Two-letter initials used in avatar badges.
  String get initials {
    final parts = username
        .replaceAll('_', ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) {
      final single = parts.first;
      return single.substring(0, single.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String get displayName {
    final cleaned = username.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return 'Volunteer';
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'passwordDigest': passwordDigest,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      username: json['username'] as String? ?? 'volunteer',
      email: json['email'] as String? ?? '',
      passwordDigest: json['passwordDigest'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
