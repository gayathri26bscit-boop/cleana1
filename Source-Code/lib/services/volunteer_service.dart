import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/volunteer_profile.dart';
import 'storage_service.dart';

/// Result returned from registering a volunteer.
class VolunteerRegistrationResult {
  const VolunteerRegistrationResult._({
    required this.success,
    this.profile,
    this.errorMessage,
  });

  const VolunteerRegistrationResult.ok(VolunteerProfile profile)
      : this._(success: true, profile: profile);

  const VolunteerRegistrationResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final VolunteerProfile? profile;
  final String? errorMessage;
}

/// Manages local registration and persistence of community volunteers.
class VolunteerService extends ChangeNotifier {
  VolunteerService(this._storage);

  final StorageService _storage;
  final List<VolunteerProfile> _volunteers = [];

  List<VolunteerProfile> get allVolunteers => List.unmodifiable(_volunteers);
  int get totalRegistered => _volunteers.length;

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.volunteersStorageKey);
    _volunteers.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _volunteers.add(VolunteerProfile.fromJson(entry));
          }
        }
      } catch (_) {
        _volunteers.clear();
      }
    }
    notifyListeners();
  }

  Future<VolunteerRegistrationResult> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String address,
    String? preferredCampaignId,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final duplicate = _volunteers.any((v) => v.email == normalizedEmail);
    if (duplicate) {
      return const VolunteerRegistrationResult.failure(
        'This email is already registered as a volunteer.',
      );
    }

    final profile = VolunteerProfile(
      id: 'vol_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phoneNumber: phoneNumber.trim(),
      address: address.trim(),
      preferredCampaignId: preferredCampaignId,
      registeredAt: DateTime.now(),
    );

    _volunteers.insert(0, profile);
    await _persist();
    notifyListeners();
    return VolunteerRegistrationResult.ok(profile);
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_volunteers.map((v) => v.toJson()).toList());
    return _storage.setString(AppConstants.volunteersStorageKey, encoded);
  }
}
