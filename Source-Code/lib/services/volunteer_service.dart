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

    if (_volunteers.isEmpty) {
      _volunteers.addAll(_seedVolunteers());
      await _persist();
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

  static List<VolunteerProfile> _seedVolunteers() {
    final now = DateTime(2026, 12, 20);
    return [
      VolunteerProfile(
        id: 'vol_ananya',
        name: 'Ananya Raman',
        email: 'ananya.r@cleana.org',
        phoneNumber: '+91 98401 11223',
        address: '14 Gandhi Nagar, Adyar, Chennai',
        preferredCampaignId: 'marina_sunrise',
        registeredAt: now,
      ),
      VolunteerProfile(
        id: 'vol_karthik',
        name: 'Karthik Menon',
        email: 'karthik.m@cleana.org',
        phoneNumber: '+91 98402 33445',
        address: '28 2nd Cross St, Mylapore, Chennai',
        preferredCampaignId: 'marina_sunrise',
        registeredAt: now,
      ),
      VolunteerProfile(
        id: 'vol_priya',
        name: 'Priya Subramanian',
        email: 'priya.s@cleana.org',
        phoneNumber: '+91 98403 55667',
        address: '9 3rd Avenue, Besant Nagar, Chennai',
        preferredCampaignId: 'marina_sunrise',
        registeredAt: now,
      ),
      VolunteerProfile(
        id: 'vol_rohan',
        name: 'Rohan Verma',
        email: 'rohan.v@cleana.org',
        phoneNumber: '+91 98404 77889',
        address: '45 Race Course Rd, Guindy, Chennai',
        preferredCampaignId: 'guindy_park',
        registeredAt: now,
      ),
      VolunteerProfile(
        id: 'vol_suresh',
        name: 'Suresh Babu',
        email: 'suresh.b@cleana.org',
        phoneNumber: '+91 98405 99001',
        address: '7 River View Rd, Adyar, Chennai',
        preferredCampaignId: 'adyar_riverbank',
        registeredAt: now,
      ),
    ];
  }
}
