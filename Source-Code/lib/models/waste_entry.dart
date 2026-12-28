/// Category of collected waste recorded during a cleanup campaign.
enum WasteType {
  plastic('Plastic'),
  organic('Organic'),
  paper('Paper'),
  metal('Metal'),
  mixed('Mixed');

  const WasteType(this.label);

  final String label;

  static WasteType fromName(String? value) {
    for (final type in WasteType.values) {
      if (type.name == value || type.label == value) return type;
    }
    return WasteType.mixed;
  }
}

/// Immutable record of waste collected during a cleanup campaign.
class WasteEntry {
  const WasteEntry({
    required this.id,
    required this.campaignId,
    required this.type,
    required this.weightKg,
    required this.recordedAt,
    this.notes = '',
  });

  final String id;
  final String campaignId;
  final WasteType type;
  final double weightKg;
  final DateTime recordedAt;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'type': type.name,
        'weightKg': weightKg,
        'recordedAt': recordedAt.toIso8601String(),
        'notes': notes,
      };

  factory WasteEntry.fromJson(Map<String, dynamic> json) {
    final rawWeight = json['weightKg'];
    final weight = rawWeight is num ? rawWeight.toDouble() : 0.0;
    return WasteEntry(
      id: json['id'] as String? ?? '',
      campaignId: json['campaignId'] as String? ?? '',
      type: WasteType.fromName(json['type'] as String?),
      weightKg: weight,
      recordedAt: DateTime.tryParse(json['recordedAt'] as String? ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String? ?? '',
    );
  }
}
