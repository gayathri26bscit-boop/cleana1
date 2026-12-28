/// Type of sanitation or waste issue reported by a community member.
enum ComplaintCategory {
  overflowingBin('Overflowing Bin'),
  illegalDumping('Illegal Dumping'),
  drainage('Drainage'),
  plasticLitter('Plastic Litter'),
  other('Other');

  const ComplaintCategory(this.label);

  final String label;

  static ComplaintCategory fromName(String? value) {
    for (final cat in ComplaintCategory.values) {
      if (cat.name == value || cat.label == value) return cat;
    }
    return ComplaintCategory.other;
  }
}

/// Urgency level of a reported unclean public place.
enum ComplaintSeverity {
  low('Low'),
  medium('Medium'),
  high('High');

  const ComplaintSeverity(this.label);

  final String label;

  static ComplaintSeverity fromName(String? value) {
    for (final s in ComplaintSeverity.values) {
      if (s.name == value || s.label == value) return s;
    }
    return ComplaintSeverity.medium;
  }
}

/// Lifecycle status of a submitted community complaint.
enum ComplaintStatus {
  submitted('Submitted'),
  inReview('In Review'),
  resolved('Resolved');

  const ComplaintStatus(this.label);

  final String label;

  static ComplaintStatus fromName(String? value) {
    for (final status in ComplaintStatus.values) {
      if (status.name == value || status.label == value) return status;
    }
    return ComplaintStatus.submitted;
  }
}

/// Immutable report representing an unclean public place complaint.
class ComplaintReport {
  const ComplaintReport({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.severity,
    required this.description,
    required this.reporterName,
    required this.createdAt,
    this.status = ComplaintStatus.submitted,
    this.hasPhotoEvidence = false,
  });

  final String id;
  final String title;
  final String location;
  final ComplaintCategory category;
  final ComplaintSeverity severity;
  final String description;
  final String reporterName;
  final ComplaintStatus status;
  final DateTime createdAt;
  final bool hasPhotoEvidence;

  ComplaintReport copyWith({
    String? id,
    String? title,
    String? location,
    ComplaintCategory? category,
    ComplaintSeverity? severity,
    String? description,
    String? reporterName,
    ComplaintStatus? status,
    DateTime? createdAt,
    bool? hasPhotoEvidence,
  }) {
    return ComplaintReport(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      reporterName: reporterName ?? this.reporterName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      hasPhotoEvidence: hasPhotoEvidence ?? this.hasPhotoEvidence,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'category': category.name,
        'severity': severity.name,
        'description': description,
        'reporterName': reporterName,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'hasPhotoEvidence': hasPhotoEvidence,
      };

  factory ComplaintReport.fromJson(Map<String, dynamic> json) {
    return ComplaintReport(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: ComplaintCategory.fromName(json['category'] as String?),
      severity: ComplaintSeverity.fromName(json['severity'] as String?),
      description: json['description'] as String? ?? '',
      reporterName: json['reporterName'] as String? ?? 'Resident',
      status: ComplaintStatus.fromName(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      hasPhotoEvidence: json['hasPhotoEvidence'] as bool? ?? false,
    );
  }
}
