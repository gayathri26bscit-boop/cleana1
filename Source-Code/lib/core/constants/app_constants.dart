/// Application-wide constants for Cleana.
abstract final class AppConstants {
  static const String appName = 'Cleana';
  static const String appTagline = 'Community Cleanup Hub';

  // Storage keys
  static const String usersStorageKey = 'cleana_users_v1';
  static const String activeUserStorageKey = 'cleana_active_user_v1';
  static const String campaignsStorageKey = 'cleana_campaigns_v1';
  static const String tasksStorageKey = 'cleana_tasks_v1';
  static const String volunteersStorageKey = 'cleana_volunteers_v1';
  static const String notificationsStorageKey = 'cleana_notifications_v1';
  static const String complaintsStorageKey = 'cleana_complaints_v1';
  static const String wasteLogsStorageKey = 'cleana_waste_logs_v1';
  static const String attendanceStorageKey = 'cleana_attendance_v1';
  static const String feedbackStorageKey = 'cleana_feedback_v1';
  static const String themeModeStorageKey = 'cleana_theme_mode_v1';

  // Spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double space2xl = 24;

  // Radii tokens
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 24;
  static const double radiusFull = 999;

  // Default locations
  static const List<String> locations = [
    'Adyar, Chennai',
    'Besant Nagar',
    'Guindy Zone',
    'Mylapore',
  ];

  // Monthly impact goal (kg)
  static const int monthlyWasteGoalKg = 1500;
  static const int baseWasteClearedKg = 1420;
  static const int baseCampaignsCompleted = 18;
  static const int baseVolunteersCount = 312;
  static const int activeZonesCount = 9;
}
