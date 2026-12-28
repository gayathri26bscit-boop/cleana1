# Changelog

---

## [276254f] - 2026-12-28 21:53:03 IST

- **Progression**: `34a5ba7` --> `76c5df4` --> `276254f`
- **Old Commit Hash**: `34a5ba7`
- **New Commit Hash**: `276254f`
- **Timestamp (IST)**: `2026-12-28 21:53:03 IST`
- **Commit Message**: `chore(release): add Cleana v1.0.0 release APK`

### Progression Summary
Built the release Android APK for Cleana `1.0.0+1` from `Source-Code/` (`flutter build apk --release`, `51.4MB` / `53,915,705` bytes) after installing Android SDK Platform 35 and CMake 3.22.1.
Copied the artifact to `apk/cleana-1.0.0.apk` matching the repository convention and added `apk/README.md` with install commands, source commit (`76c5df4`), and SHA-256 checksum.
Confirmed the build uses Flutter's default debug signing config for demo/testing distribution; configure a production keystore prior to Play Store publishing.

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`740` bytes, last updated `2026-12-28 21:47:12 IST`).
Raw keylogger contents were intentionally not inspected or included to avoid exposing sensitive input; file metadata only was verified.
Both staged files in `276254f` are the release APK artifact and accompanying README under `apk/`.

---

## [34a5ba7] - 2026-12-28 21:37:51 IST

- **Progression**: `c000776` --> `c0dc861` --> `34a5ba7`
- **Old Commit Hash**: `c000776`
- **New Commit Hash**: `34a5ba7`
- **Timestamp (IST)**: `2026-12-28 21:37:51 IST`
- **Commit Message**: `feat(navigation): unify home, auth, dashboard, campaigns, volunteers, notifications and reports`

### Progression Summary
Added reusable `NotificationBellButton` with live unread badge (`99+` cap) and unified all 7 core views (`Home`, `Campaigns`, `Dashboard`, `Volunteers`, `Notifications`, `Reports`, `Profile` with `Log Out` back to `AuthScreen`) inside `AppShell`.
Configured a 5-tab mobile `NavigationBar` with 1-tap `Notifications` and `Reports` actions in every primary AppBar, and a scrollable tablet/laptop `NavigationRail` displaying all 7 destinations with a live unread badge on `Notifications`.
Upgraded `VolunteerDashboardScreen` with `ResponsiveContainer`, a 2-column laptop grid, and task-assignment shortcut; added an end-to-end connected-navigation test in `responsive_test.dart`, passing `flutter analyze` (0 issues) and 29/29 tests.

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`575` bytes, last updated `2026-12-28 21:37:37 IST`).
Raw keylogger contents were intentionally not inspected or included to avoid exposing sensitive input; file metadata only was verified.
All 8 staged files in `34a5ba7` are clean Dart source and test changes under `Source-Code/`.

---

## [c000776] - 2026-12-28 21:30:07 IST

- **Progression**: `d51f67a` --> `854acb8` --> `c000776`
- **Old Commit Hash**: `d51f67a`
- **New Commit Hash**: `c000776`
- **Timestamp (IST)**: `2026-12-28 21:30:07 IST`
- **Commit Message**: `feat(responsive): add adaptive layouts for smartphones, tablets and laptops`

### Progression Summary
Added `responsive.dart` (`DeviceSize`, `ResponsiveBreakpoints`, `ResponsiveContext`, `ResponsiveContainer`, `ResponsiveGrid`) and updated `AppShell` to switch between bottom `NavigationBar` (smartphones), compact `NavigationRail` (tablets), and extended `NavigationRail` sidebar (laptops) with a 1/2/3-column Profile grid.
Upgraded `AuthScreen` (split-screen brand pane on tablets/laptops), `HomeScreen`, `CampaignListScreen` (1/2/3-column grid), `DashboardScreen` (4-across KPIs and side-by-side analytics on wide screens), and `CampaignReportScreen`, plus overflow hardening across 5 card/banner widgets.
Added `responsive_test.dart` covering `390x844`, `768x1024`, `1440x900`, and `1280x800` viewports and aligned the `widget_test.dart` Auth assertion for tablet width, passing `flutter analyze` (0 issues) and 28/28 tests.

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`400` bytes, last updated `2026-12-28 21:29:46 IST`).
Raw keylogger contents were intentionally not inspected or included to avoid exposing sensitive input; file metadata only was verified.
All 14 staged files in `c000776` are clean Dart source and test changes under `Source-Code/`.

---

## [d51f67a] - 2026-12-28 21:16:27 IST

- **Progression**: `1cac688` --> `2bd148c` --> `d51f67a`
- **Old Commit Hash**: `1cac688`
- **New Commit Hash**: `d51f67a`
- **Timestamp (IST)**: `2026-12-28 21:16:27 IST`
- **Commit Message**: `feat(reports): add campaign report page with activities, volunteers, complaints and logs`

### Progression Summary
Added `CampaignReportScreen` under `Source-Code/lib/features/reports/` aggregating completed activities, volunteer rosters, complaints status counts, waste collection totals, and feedback reviews behind a campaign scope filter strip and clipboard `Export` action.
Wired navigation from both `AdminDashboardScreen` (`Reports` tab `Full Campaign Report` card via optional `onOpenCampaignReport` callback) and the top of `AppShell` Profile tab, removing an extra callback accidentally added to `DashboardScreen`.
Added a widget test covering the Campaign Report page and updated the `Community Announcements` test scroll offset, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (23/23 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`236` bytes, last updated `2026-12-28 21:16:14 IST`).
Raw keylogger contents were intentionally not inspected or included to avoid exposing sensitive input; file metadata only was verified.
All 4 staged files in `d51f67a` are clean Dart source and test changes under `Source-Code/`.

---

## [1cac688] - 2026-12-28 21:12:14 IST

- **Progression**: `9981b5d` --> `4e8c6f9` --> `1cac688`
- **Old Commit Hash**: `9981b5d`
- **New Commit Hash**: `1cac688`
- **Timestamp (IST)**: `2026-12-28 21:12:14 IST`
- **Commit Message**: `feat(admin): add administrator dashboard for campaigns, volunteers, complaints and reports`

### Progression Summary
Added `AdminDashboardScreen` under `Source-Code/lib/features/admin/` uniting all operational services (`CampaignService`, `VolunteerService`, `ComplaintService`, `WasteService`, `FeedbackService`) behind an Administrator Control Center banner, 2x2 KPI grid, quick actions, and a 4-section switcher (`Campaigns`, `Volunteers`, `Complaints`, `Reports`).
Enabled direct campaign inspection, volunteer attendance/task shortcuts, complaint lifecycle transitions (`Review` / `Resolve` / `Reopen`), and links to Waste Collection, Campaign Progress, and Feedback reports.
Wired navigation from both `DashboardScreen` (shield icon in AppBar) and the top of `AppShell` Profile tab, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (22/22 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`0` bytes, created `2026-12-28 21:03:58 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 4 staged files in `1cac688` are clean Dart source and test changes under `Source-Code/`.

---

## [9981b5d] - 2026-12-28 21:07:43 IST

- **Progression**: `6b49231` --> `3be3ce8` --> `9981b5d`
- **Old Commit Hash**: `6b49231`
- **New Commit Hash**: `9981b5d`
- **Timestamp (IST)**: `2026-12-28 21:07:43 IST`
- **Commit Message**: `feat(recycling): add recycling awareness page with bin illustrations`

### Progression Summary
Added `WasteBinIllustration` and `RecyclingAwarenessScreen` under `Source-Code/lib/features/recycling/` with offline `CustomPainter` color-coded waste bin illustrations (Green, Blue, Amber, Red), Accepted (Do) and Avoid (Don't) lists, a 3R summary strip, and Quick Sorting Tips.
Wired navigation from both `WasteTrackingScreen` (guide icon in AppBar) and `AppShell` Profile tab (`Recycling Awareness` card).
Added a widget test verifying segregation bins and sorting guide display, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (21/21 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`0` bytes, created `2026-12-28 21:03:58 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 5 staged files in `9981b5d` are clean Dart source and test changes under `Source-Code/`.

---

## [6b49231] - 2026-12-28 21:04:07 IST

- **Progression**: `4db412f` --> `24e37a9` --> `6b49231`
- **Old Commit Hash**: `4db412f`
- **New Commit Hash**: `6b49231`
- **Timestamp (IST)**: `2026-12-28 21:04:07 IST`
- **Commit Message**: `feat(progress): add campaign progress page with bars and percentages`

### Progression Summary
Added `CampaignProgressScreen` under `Source-Code/lib/features/campaigns/` aggregating live progress metrics from `CampaignService` and `WasteService` into an Overall Progress hero card, segmented tier filter (`All`, `70%+`, `Under 70%`), and per-campaign cards with master progress bar, completion percentage badge, and sub-bars for Volunteers, Tasks, and Waste Collected.
Wired navigation from both `CampaignListScreen` (trend icon in AppBar) and `AppShell` Profile tab (`Campaign Progress` card).
Added a widget test for Campaign Progress and updated the Volunteer Registration test to navigate via Home → `Squads`, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (20/20 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__21-03-58.log` (`0` bytes, created `2026-12-28 21:03:58 IST`).
No captured keystrokes were present in this new session log file to compare against the commit.
All 4 staged files in `6b49231` are clean Dart source and test changes under `Source-Code/`.

---

## [4db412f] - 2026-12-28 20:58:03 IST

- **Progression**: `d8e24b8` --> `198d629` --> `4db412f`
- **Old Commit Hash**: `d8e24b8`
- **New Commit Hash**: `4db412f`
- **Timestamp (IST)**: `2026-12-28 20:58:03 IST`
- **Commit Message**: `feat(announcements): add community announcements page with events and info`

### Progression Summary
Added `CommunityAnnouncementsScreen` under `Source-Code/lib/features/announcements/` featuring a green Pinned Notice advisory banner, live Upcoming Events pulled from `CampaignService` (with `View Calendar` shortcut), Latest Announcements feed pulled from `NotificationService`, an inline `+ Post` sheet, and Important Information guideline cards.
Wired navigation from both `NotificationsScreen` (megaphone icon in AppBar) and `AppShell` Profile tab (`Community Announcements` card).
Added a widget test and stabilized 3 navigation tests via Dashboard AppBar shortcuts, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (19/19 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 4 staged files in `4db412f` are clean Dart source and test changes under `Source-Code/`.

---

## [d8e24b8] - 2026-12-28 20:51:48 IST

- **Progression**: `a366402` --> `40598d6` --> `d8e24b8`
- **Old Commit Hash**: `a366402`
- **New Commit Hash**: `d8e24b8`
- **Timestamp (IST)**: `2026-12-28 20:51:48 IST`
- **Commit Message**: `feat(feedback): add volunteer campaign feedback form and reviews`

### Progression Summary
Added `CampaignFeedback` and `FeedbackService` with `shared_preferences` persistence, star ratings (1–5), highlight tags, recommendation flag, average rating calculation, and seeded reviews.
Created `VolunteerFeedbackScreen` under `Source-Code/lib/features/feedback/` featuring an average rating hero banner, campaign dropdown, pre-filled volunteer name, interactive 5-star rating selector, highlight chips, validated comment box, recommend switch, and Recent Feedback feed.
Wired navigation from `AppShell` Profile tab (`Campaign Feedback` card) and added unit/widget tests, passing `flutter analyze` (0 issues), `feedback_service_test.dart` (1/1 passed), and `widget_test.dart` (18/18 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 9 staged files in `d8e24b8` are clean Dart source and test changes under `Source-Code/`.

---

## [a366402] - 2026-12-28 20:47:24 IST

- **Progression**: `5f1a7f1` --> `05f27b2` --> `a366402`
- **Old Commit Hash**: `5f1a7f1`
- **New Commit Hash**: `a366402`
- **Timestamp (IST)**: `2026-12-28 20:47:24 IST`
- **Commit Message**: `feat(tasks): add cleanup checklist UI with completed and pending indicators`

### Progression Summary
Added `CleanupChecklistScreen` under `Source-Code/lib/features/tasks/` featuring a checklist progress bar, percentage badge, twin Completed/Pending indicator pills, campaign scope chips, status segmented filter (`All`, `Completed`, `Pending`), and checkable activity cards reusing `CampaignService` and `AddTaskSheet`.
Wired navigation from both `DashboardScreen` (checklist icon in AppBar) and `AppShell` Profile tab (`Cleanup Checklist` card).
Added a widget test confirming Completed and Pending indicators render cleanly, passing `flutter analyze` (0 issues) and `test/widget_test.dart` (17/17 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 4 staged files in `a366402` are clean Dart source and test changes under `Source-Code/`.

---

## [5f1a7f1] - 2026-12-28 20:43:46 IST

- **Progression**: `ae653b6` --> `cbea51e` --> `5f1a7f1`
- **Old Commit Hash**: `ae653b6`
- **New Commit Hash**: `5f1a7f1`
- **Timestamp (IST)**: `2026-12-28 20:43:46 IST`
- **Commit Message**: `feat(attendance): add volunteer attendance page with present/absent tracking`

### Progression Summary
Added `AttendanceService` and `AttendanceStatus` (`present`, `absent`, `unmarked`) with `shared_preferences` persistence, bulk actions (`markAll`), status counters, and seeded attendance for `Marina Beach Sunrise Drive`.
Created `VolunteerAttendanceScreen` under `Source-Code/lib/features/volunteers/` featuring a campaign selector dropdown, live Present/Absent/Unmarked counters, All Present/Reset actions, filter pills, and per-volunteer Present/Absent toggle buttons.
Wired navigation from both `VolunteerDashboardScreen` (checklist icon in AppBar) and `AppShell` Profile tab, passing `flutter analyze` (0 issues), `attendance_service_test.dart` (1/1 passed), and `widget_test.dart` (16/16 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 9 staged files in `5f1a7f1` are clean Dart source and test changes under `Source-Code/`.

---

## [ae653b6] - 2026-12-28 20:39:33 IST

- **Progression**: `babe5b9` --> `0bcfb48` --> `ae653b6`
- **Old Commit Hash**: `babe5b9`
- **New Commit Hash**: `ae653b6`
- **Timestamp (IST)**: `2026-12-28 20:39:33 IST`
- **Commit Message**: `feat(gallery): add interactive before-and-after cleanup gallery`

### Progression Summary
Added `GalleryItem`, `BeforeAfterSlider`, and `BeforeAfterGalleryScreen` under `Source-Code/lib/features/gallery/` featuring interactive draggable split-screen comparisons with offline `CustomPainter` scenes (`BEFORE` vs `AFTER`) for `Beach`, `Park`, `River`, and `Street` completed campaigns.
Included a summary banner (`4 Completed Drives`, `1,195 kg` cleared), category filter chips, location/date details, and waste-cleared/volunteer pills on each card.
Wired navigation from both `WasteTrackingScreen` (compare icon in AppBar) and `AppShell` Profile tab (`Before & After Gallery` card), passing `flutter analyze` (0 issues) and `test/widget_test.dart` (15/15 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 6 staged files in `ae653b6` are clean Dart source and test changes under `Source-Code/`.

---

## [babe5b9] - 2026-12-28 20:32:56 IST

- **Progression**: `9ce3bbd` --> `760b5ce` --> `babe5b9`
- **Old Commit Hash**: `9ce3bbd`
- **New Commit Hash**: `babe5b9`
- **Timestamp (IST)**: `2026-12-28 20:32:56 IST`
- **Commit Message**: `feat(waste): add waste collection tracking dashboard and logging`

### Progression Summary
Added `WasteEntry` and `WasteService` with `shared_preferences` persistence, waste-type categorization (`Plastic`, `Organic`, `Paper`, `Metal`, `Mixed`), monthly goal progress, per-campaign targets/totals, and seeded collection logs (`1,220 kg`).
Created `WasteTrackingScreen` under `Source-Code/lib/features/waste/` featuring a total collected hero card, waste breakdown horizontal bar chart, campaign progress bars, recent collection logs feed, and a `+ Log` modal bottom sheet.
Wired navigation from both `DashboardScreen` (recycling icon) and `AppShell` Profile tab (`Waste Tracking` card), passing `flutter analyze` (0 issues) and `flutter test` (28/28 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 10 staged files in `babe5b9` are clean Dart source and test changes under `Source-Code/`.

---

## [9ce3bbd] - 2026-12-28 20:28:15 IST

- **Progression**: `9032095` --> `c8dafae` --> `9ce3bbd`
- **Old Commit Hash**: `9032095`
- **New Commit Hash**: `9ce3bbd`
- **Timestamp (IST)**: `2026-12-28 20:28:15 IST`
- **Commit Message**: `feat(complaints): add complaint registration page for unclean public places`

### Progression Summary
Added `ComplaintReport` and `ComplaintService` with `shared_preferences` persistence, categories, severity levels, statuses (`Submitted`, `In Review`, `Resolved`), and seeded community examples.
Created `ComplaintRegistrationScreen` under `Source-Code/lib/features/complaints/` with validated inputs for issue title, category chips, location with quick zone chips, severity segmented toggle, multiline description, photo evidence toggle, and a Recent Reports feed with live status toggles.
Wired the `Report` quick action button on `HomeScreen` and `Profile` card in `AppShell` to open the form and auto-post new complaint alerts to `NotificationService`; verified with `flutter analyze` (0 issues) and all 26 unit/widget tests passing.

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 10 staged files in `9ce3bbd` are clean Dart source and test changes under `Source-Code/`.

---

## [9032095] - 2026-12-28 20:21:56 IST

- **Progression**: `280e74e` --> `58c0bbc` --> `9032095`
- **Old Commit Hash**: `280e74e`
- **New Commit Hash**: `9032095`
- **Timestamp (IST)**: `2026-12-28 20:21:56 IST`
- **Commit Message**: `feat(notifications): add notification center with live announcements and unread badge`

### Progression Summary
Added `AppNotification` and `NotificationService` with `shared_preferences` persistence, seeded announcements/updates/reminders, unread counts, `markAsRead`, `markAllAsRead`, `dismiss`, and `addAnnouncement`.
Created `NotificationsScreen` under `Source-Code/lib/features/notifications/` with filter chips (`All`, `Unread`, `Announcements`, `Updates`), swipe-to-dismiss cards, `Mark all read`, and `View campaign` deep links into `CampaignDetailsScreen`.
Connected the live unread badge count to the `HomeScreen` bell icon, auto-posted announcements when new campaigns are registered in `AppShell`, and added unit/widget tests passing `flutter analyze` (0 issues) and `flutter test` (24/24 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 10 staged files in `9032095` are clean Dart source and test changes under `Source-Code/`.

---

## [280e74e] - 2026-12-28 20:18:23 IST

- **Progression**: `6abe9a7` --> `bbd4864` --> `280e74e`
- **Old Commit Hash**: `6abe9a7`
- **New Commit Hash**: `280e74e`
- **Timestamp (IST)**: `2026-12-28 20:18:23 IST`
- **Commit Message**: `feat(search): add campaign search page by name, date, and location`

### Progression Summary
Added `CampaignSearchScreen` under `Source-Code/lib/features/campaigns/` with live multi-criteria filtering by campaign name/description, scheduled date picker, location input with quick neighborhood chips, category pills, and a Reset action.
Reused `CampaignDetailCard` for search results (supporting tap-to-details, bookmarking, and live `Participate` / `Participating` toggles) and wired navigation from both `CampaignListScreen` (search icon in AppBar) and `AppShell` Profile tab.
Added a widget test verifying name, date, and location filter controls and live filtering, passing `flutter analyze` (0 issues) and `flutter test` (22/22 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 4 staged files in `280e74e` are clean Dart source and test changes under `Source-Code/`.

---

## [6abe9a7] - 2026-12-28 20:15:29 IST

- **Progression**: `f2eb8e3` --> `f8f55ad` --> `6abe9a7`
- **Old Commit Hash**: `f2eb8e3`
- **New Commit Hash**: `6abe9a7`
- **Timestamp (IST)**: `2026-12-28 20:15:29 IST`
- **Commit Message**: `feat(schedule): add interactive cleanup schedule calendar UI`

### Progression Summary
Added `CleanupScheduleScreen` and `MonthCalendarCard` under `Source-Code/lib/features/schedule/` with prev/next month navigation, soft mint highlights and dot markers for upcoming campaign dates, and tap-to-filter date agendas reusing `CampaignListTile`.
Added persisted `scheduledDate` to `CleanupCampaign`, populated exact upcoming dates for the seeded drives in `CampaignService`, and passed `_selectedDate` from `CampaignRegistrationScreen` so newly created drives appear on the calendar.
Wired navigation from `HomeScreen` (calendar icon in AppBar) and `AppShell` Profile tab (`Cleanup Schedule` card), verified cleanly with `flutter analyze` (0 issues) and `flutter test` (21/21 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 9 staged files in `6abe9a7` are clean Dart source and test changes under `Source-Code/`.

---

## [f2eb8e3] - 2026-12-28 20:10:42 IST

- **Progression**: `969ec92` --> `0bf5365` --> `f2eb8e3`
- **Old Commit Hash**: `969ec92`
- **New Commit Hash**: `f2eb8e3`
- **Timestamp (IST)**: `2026-12-28 20:10:42 IST`
- **Commit Message**: `feat(tasks): add admin task assignment and reassignment page`

### Progression Summary
Added `TaskAssignmentScreen` under `Source-Code/lib/features/tasks/` featuring a Coordinator Console header, cleanup activity input with quick-fill chips, campaign and volunteer dropdown pickers, due date picker, and live current-assignments list with status toggles and a reassign dialog.
Added persisted `reassignTask` to `CampaignService` and wired navigation from both `DashboardScreen` (`Assign` button) and `AppShell` Profile tab (`Task Assignment` card).
Added unit and widget tests covering task assignment and reassignment, passing `flutter analyze` (0 issues) and `flutter test` (20/20 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 6 staged files in `f2eb8e3` are clean Dart source and test changes under `Source-Code/`.

---

## [969ec92] - 2026-12-28 20:07:49 IST

- **Progression**: `4a66249` --> `4803268` --> `969ec92`
- **Old Commit Hash**: `4a66249`
- **New Commit Hash**: `969ec92`
- **Timestamp (IST)**: `2026-12-28 20:07:49 IST`
- **Commit Message**: `feat(volunteers): add volunteer management dashboard with contacts and tasks`

### Progression Summary
Added `VolunteerDashboardScreen` and `VolunteerCard` under `Source-Code/lib/features/volunteers/` showing volunteer names, contact details (email, phone, address), assigned tasks with live completion toggles, summary KPIs, search, status filters, and an inline Assign Task action.
Seeded 5 default community volunteers in `VolunteerService` matching existing campaign tasks, and added optional `initialAssignee` pre-fill to `AddTaskSheet`.
Wired navigation from both `DashboardScreen` and `AppShell` Profile tab, verified cleanly with `flutter analyze` (0 issues) and `flutter test` (19/19 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in that log file to compare against this commit.
All 8 staged files in `969ec92` are clean Dart source and test changes under `Source-Code/`.

---

## [4a66249] - 2026-12-28 20:02:51 IST

- **Progression**: `94c5c0f` --> `2431203` --> `4a66249`
- **Old Commit Hash**: `94c5c0f`
- **New Commit Hash**: `4a66249`
- **Timestamp (IST)**: `2026-12-28 20:02:51 IST`
- **Commit Message**: `feat(campaigns): add campaign details page with event and volunteer info`

### Progression Summary
Added `CampaignDetailsScreen` under `Source-Code/lib/features/campaigns/` featuring a full-width category banner with bookmark toggle, Event Information card, Date & Location card, Volunteer Details card (progress bar, organizer, registered volunteers, and `Register as Volunteer` CTA), and a sticky Participate bottom bar.
Added tap callbacks to `CampaignDetailCard`, `FeaturedCampaignCard`, and `CampaignListTile` and wired navigation from both Home and Campaigns screens via `AppShell`.
Formatted the updated card widgets and added a widget test verifying details navigation, passing `flutter analyze` (0 issues) and `flutter test` (18/18 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__20-02-39.log` (`0` bytes, created `2026-12-28 20:02:39 IST`).
No captured keystrokes were present in this new session log file to compare against the commit.
All 8 staged files in `4a66249` are clean Dart source and test changes under `Source-Code/`.

---

## [94c5c0f] - 2026-12-28 19:59:08 IST

- **Progression**: `a9eb4b6` --> `4ccc98c` --> `94c5c0f`
- **Old Commit Hash**: `a9eb4b6`
- **New Commit Hash**: `94c5c0f`
- **Timestamp (IST)**: `2026-12-28 19:59:08 IST`
- **Commit Message**: `feat(campaigns): add campaign list page with banners and participate buttons`

### Progression Summary
Added `CampaignListScreen` and `CampaignDetailCard` under `Source-Code/lib/features/campaigns/` featuring search, category filter chips, descriptions, participation progress bars, bookmarking, and live `Participate` / `Participating` buttons.
Upgraded `CampaignBanner` to render distinct offline `CustomPainter` eco-landscape illustrations for `Beach`, `Park`, `River`, and `Street` categories and populated descriptions for all seeded campaigns in `CampaignService`.
Replaced the `Explore` placeholder tab with the `Campaigns` tab in `AppShell`, verified cleanly with `flutter analyze` (0 issues) and `flutter test` (17/17 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__19-00-03.log` (`2,826` bytes, last updated `2026-12-28 19:46:39 IST`).
No additional bytes were appended to that log file since the previous commit checkpoint (`a9eb4b6`).
All 7 staged files in `94c5c0f` are clean Dart source and test changes under `Source-Code/`.

---

## [a9eb4b6] - 2026-12-28 19:54:29 IST

- **Progression**: `e09d72d` --> `e6a95ed` --> `a9eb4b6`
- **Old Commit Hash**: `e09d72d`
- **New Commit Hash**: `a9eb4b6`
- **Timestamp (IST)**: `2026-12-28 19:54:29 IST`
- **Commit Message**: `feat(volunteers): add volunteer registration form and service`

### Progression Summary
Added `VolunteerProfile` and `VolunteerService` with `shared_preferences` persistence and duplicate-email validation, plus reusable name, phone, and address validators in `Validators`.
Created `VolunteerRegistrationScreen` in `Source-Code/lib/features/volunteers/` with validated fields for full name, email address, phone number, address, and optional preferred campaign.
Wired the screen into Home (`Squads` quick action) and Profile (`Volunteer Registration` card showing live count), verified with `flutter analyze` (0 issues) and `flutter test` (16/16 passed).

### Keylogger Report
The newest log file in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__19-00-03.log` (`2,826` bytes, last updated `2026-12-28 19:46:39 IST`).
The log file grew from `0` bytes to `2,826` bytes, confirming active session logging prior to this commit (raw contents omitted from the changelog to avoid exposing any sensitive input).
All 12 staged files in `a9eb4b6` are clean Dart source and test changes under `Source-Code/`.

---

## [e09d72d] - 2026-12-28 19:46:48 IST

- **Progression**: `2542953` --> `69d9a3c` --> `e09d72d`
- **Old Commit Hash**: `2542953`
- **New Commit Hash**: `e09d72d`
- **Timestamp (IST)**: `2026-12-28 19:46:48 IST`
- **Commit Message**: `feat(campaigns): add full campaign registration page`

### Progression Summary
Added `CampaignRegistrationScreen` in `Source-Code/lib/features/campaigns/` with validated inputs for campaign name, category chips, date picker, time picker, location with quick zone chips, volunteer goal, and multiline description.
Extended `CleanupCampaign` and `CampaignService.createCampaign(...)` to persist campaign descriptions and custom locations, and displayed descriptions on `FeaturedCampaignCard`.
Wired the `+` FAB and Home create buttons in `AppShell` to open the registration page, verified cleanly with `flutter analyze` (0 issues) and `flutter test` (13/13 passed).

### Keylogger Report
The newest log file found in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__19-00-03.log`, which is still 0 bytes.
No captured keystrokes were available in that log file to compare against this commit.
All 7 staged files in `e09d72d` were clean Dart source and test changes under `Source-Code/`.

---

## [2542953] - 2026-12-28 19:42:27 IST

- **Progression**: `c6b705c` --> `27a46b1` --> `2542953`
- **Old Commit Hash**: `c6b705c`
- **New Commit Hash**: `2542953`
- **Timestamp (IST)**: `2026-12-28 19:42:27 IST`
- **Commit Message**: `feat(dashboard): add campaign metrics, charts, and task tracker`

### Progression Summary
Added a `CleanupTask` model and extended `CampaignService` with persisted campaign tasks, campaign scope filtering, and live KPI calculations for total campaigns, related volunteers, completed tasks, and pending tasks.
Built the Dashboard UI under `Source-Code/lib/features/dashboard/` featuring a 2x2 KPI grid, a custom radial task-completion ring, a horizontal volunteers-by-campaign bar chart, a filterable task checklist, and an Add Task bottom sheet.
Replaced the placeholder tab in `AppShell` with `DashboardScreen` and added unit/widget tests (verified with `flutter analyze` — 0 issues, and `flutter test` — 12/12 passed).

### Keylogger Report
The newest log file found in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__19-00-03.log`, which is still 0 bytes.
No captured keystrokes were available in that log file to compare against this commit.
All 12 staged files in `2542953` were clean Dart source and test changes under `Source-Code/`.

---

## [c6b705c] - 2026-12-28 19:29:00 IST

- **Progression**: `d834e95` --> `c6b705c`
- **Old Commit Hash**: `d834e95`
- **New Commit Hash**: `c6b705c`
- **Timestamp (IST)**: `2026-12-28 19:29:00 IST`
- **Commit Message**: `feat: scaffold Cleana app with auth and home screens`

### Progression Summary
Scaffolded a brand-new Flutter 3.50.3 application named Cleana inside `Source-Code/` targeting Android and Web with a green-and-white Material 3 theme (light and dark).
Added offline-first models, local storage services (`shared_preferences`), authentication screens (Log In and Sign Up with username, email, password, strength bar, and validation), and the Home campaign dashboard with search, category filters, RSVP/bookmarks, quick-create sheet, and bottom navigation.
Verified cleanly with `flutter analyze` (0 issues) and `flutter test` (10/10 unit and widget tests passing).

### Keylogger Report
The newest log file found in `Common-Template/setup/keylogger/Windows/logs/` is `2026-12-28__19-00-03.log`, which is currently 0 bytes.
No captured keystrokes were present in that log file to compare against this commit.
All changes in `c6b705c` were generated cleanly under `Source-Code/` with `android/local.properties` and build artifacts excluded.

---
