/// Immutable model representing a registered Cleana volunteer profile.
class VolunteerProfile {
  const VolunteerProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.registeredAt,
    this.preferredCampaignId,
  });

  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String address;
  final String? preferredCampaignId;
  final DateTime registeredAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VL';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'address': address,
        'preferredCampaignId': preferredCampaignId,
        'registeredAt': registeredAt.toIso8601String(),
      };

  factory VolunteerProfile.fromJson(Map<String, dynamic> json) {
    return VolunteerProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      address: json['address'] as String? ?? '',
      preferredCampaignId: json['preferredCampaignId'] as String?,
      registeredAt: DateTime.tryParse(json['registeredAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
