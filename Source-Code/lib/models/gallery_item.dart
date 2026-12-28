import 'cleanup_campaign.dart';

/// Immutable gallery entry representing a completed cleanup campaign transformation.
class GalleryItem {
  const GalleryItem({
    required this.id,
    required this.campaignTitle,
    required this.category,
    required this.location,
    required this.completedDateLabel,
    required this.wasteClearedKg,
    required this.volunteersCount,
    required this.summary,
  });

  final String id;
  final String campaignTitle;
  final CampaignCategory category;
  final String location;
  final String completedDateLabel;
  final int wasteClearedKg;
  final int volunteersCount;
  final String summary;

  static const List<GalleryItem> completedSamples = [
    GalleryItem(
      id: 'gal_marina',
      campaignTitle: 'Marina Beach South Stretch',
      category: CampaignCategory.beach,
      location: 'Marina Beach, Zone 2',
      completedDateLabel: 'Dec 20, 2026',
      wasteClearedKg: 420,
      volunteersCount: 54,
      summary:
          'Removed tangled fishing nets, plastic bottles, and foam debris across a 1.5 km shoreline.',
    ),
    GalleryItem(
      id: 'gal_guindy',
      campaignTitle: 'Guindy Walking Trail Sweep',
      category: CampaignCategory.park,
      location: 'Guindy Park East Gate',
      completedDateLabel: 'Dec 14, 2026',
      wasteClearedKg: 260,
      volunteersCount: 38,
      summary:
          'Cleared wrappers and food containers around shaded lawns and restored clean picnic spots.',
    ),
    GalleryItem(
      id: 'gal_adyar',
      campaignTitle: 'Adyar Creek Bank Restore',
      category: CampaignCategory.river,
      location: 'Adyar Eco Park',
      completedDateLabel: 'Dec 7, 2026',
      wasteClearedKg: 315,
      volunteersCount: 41,
      summary:
          'Cleared floating plastics from the wetland edge and sorted recyclables for pickup.',
    ),
    GalleryItem(
      id: 'gal_besant',
      campaignTitle: 'Besant Nagar Avenue Refresh',
      category: CampaignCategory.street,
      location: '2nd Avenue & 4th Main Rd',
      completedDateLabel: 'Nov 30, 2026',
      wasteClearedKg: 200,
      volunteersCount: 29,
      summary:
          'Swept pedestrian footpaths, cleared tree pits, and planted fresh roadside greenery.',
    ),
  ];
}
