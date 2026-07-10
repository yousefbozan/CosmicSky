import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/events_center/domain/entities/astronomy_event.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  EventType? _activeFilter;

  final List<AstronomyEvent> _events = [
    AstronomyEvent(
      id: 'evt_1',
      name: 'Perseid Meteor Shower Peak',
      description:
          'Up to 100 meteors per hour at peak. Best viewed after midnight from dark skies.',
      detailedDescription:
          'The Perseids are debris from Comet 109P/Swift-Tuttle. Earth passes through the debris trail annually. In 2026, the Moon is in Waning Crescent phase, providing excellent dark-sky conditions. ZHR (Zenithal Hourly Rate) peaks at 100. Radiant point: Perseus constellation. Recommended equipment: Naked eye, reclining chair.',
      startTime: DateTime.now().add(const Duration(days: 3)),
      endTime: DateTime.now().add(const Duration(days: 4)),
      type: EventType.meteorShower,
      visibilityScore: 94,
      peakTime: '02:00 AM local time',
      isNotificationSet: false,
      difficulty: 'Beginner',
    ),
    AstronomyEvent(
      id: 'evt_2',
      name: 'Total Lunar Eclipse',
      description:
          'The Moon passes completely through Earth\'s umbral shadow, turning a deep copper-red.',
      detailedDescription:
          'This total lunar eclipse is visible across North America, South America, Europe, and Africa. The Moon enters the penumbra at 20:14 UTC. Total phase begins at 22:28 UTC. Mid-eclipse at 23:11 UTC. Duration of totality: 83 minutes. The Moon will appear copper-red due to Rayleigh scattering of sunlight through Earth\'s atmosphere.',
      startTime: DateTime.now().add(const Duration(days: 14)),
      endTime: DateTime.now().add(const Duration(days: 14, hours: 4)),
      type: EventType.lunarEclipse,
      visibilityScore: 88,
      peakTime: '11:11 PM UTC',
      isNotificationSet: true,
      difficulty: 'Beginner',
    ),
    AstronomyEvent(
      id: 'evt_3',
      name: 'Mars-Jupiter Conjunction',
      description:
          'Mars and Jupiter appear within 0.3° of each other — both visible in the same binocular field.',
      detailedDescription:
          'This close conjunction brings Mars and Jupiter to within 18 arcminutes of each other in the constellation Leo. Through binoculars, both planets will fit in the same field of view. Mars (reddish, mag +1.1) and Jupiter (white, mag -2.0) create a striking color contrast. The event is visible from all inhabited latitudes.',
      startTime: DateTime.now().add(const Duration(days: 7)),
      endTime: DateTime.now().add(const Duration(days: 8)),
      type: EventType.conjunction,
      visibilityScore: 90,
      peakTime: '09:30 PM local',
      isNotificationSet: false,
      difficulty: 'Beginner',
    ),
    AstronomyEvent(
      id: 'evt_4',
      name: 'ISS Visible Pass — San Francisco',
      description:
          'The ISS crosses the sky in ~6 minutes. Magnitude -3.8, brighter than Venus!',
      detailedDescription:
          'The International Space Station will be visible for 6 minutes 14 seconds. Appears in the SW at 20° elevation and reaches maximum elevation of 78° before disappearing into Earth\'s shadow in the NE. At magnitude -3.8, it will be the brightest object in the night sky during the pass. No equipment needed.',
      startTime: DateTime.now().add(const Duration(hours: 18)),
      endTime: DateTime.now().add(const Duration(hours: 18, minutes: 6)),
      type: EventType.issFlyover,
      visibilityScore: 97,
      peakTime: '8:42 PM local',
      isNotificationSet: false,
      difficulty: 'Beginner',
    ),
    AstronomyEvent(
      id: 'evt_5',
      name: 'Annular Solar Eclipse',
      description:
          'The Moon covers ~94% of the Sun\'s disk, creating a spectacular "ring of fire" effect.',
      detailedDescription:
          'The annular solar eclipse path runs from Central America through South America. Outside the annular path, observers will experience a partial solar eclipse. CRITICAL SAFETY NOTE: Never observe a solar eclipse without certified ISO 12312-2 solar filters. Annularity duration: 3 minutes 32 seconds. The "ring of fire" effect occurs because the Moon is near apogee and appears slightly smaller than the Sun.',
      startTime: DateTime.now().add(const Duration(days: 45)),
      endTime: DateTime.now().add(const Duration(days: 45, hours: 3)),
      type: EventType.solarEclipse,
      visibilityScore: 76,
      peakTime: '10:22 AM UTC',
      isNotificationSet: false,
      difficulty: 'Intermediate',
    ),
    AstronomyEvent(
      id: 'evt_6',
      name: 'Leonid Meteor Shower',
      description:
          'Fast-moving, bright meteors from Comet 55P/Tempel-Tuttle debris trail.',
      detailedDescription:
          'Leonid meteors are among the fastest in the solar system (71 km/s). This year\'s activity is enhanced by the comet\'s recent perihelion passage. Expected ZHR: 15-20 per hour under dark skies. Meteors radiate from Leo constellation. Best viewing after midnight. The shower has produced legendary "meteor storms" historically (1833, 1966) with thousands per hour.',
      startTime: DateTime.now().add(const Duration(days: 22)),
      endTime: DateTime.now().add(const Duration(days: 23)),
      type: EventType.meteorShower,
      visibilityScore: 82,
      peakTime: '03:00 AM local time',
      isNotificationSet: false,
      difficulty: 'Beginner',
    ),
  ];

  List<AstronomyEvent> get _filteredEvents {
    if (_activeFilter == null) return _events;
    return _events.where((e) => e.type == _activeFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Events Center', style: theme.textTheme.displayMedium),
                    Text(
                      'Upcoming Celestial Phenomena',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            null,
                            'All Events',
                            Icons.public_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            EventType.meteorShower,
                            'Meteors',
                            Icons.blur_on_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            EventType.lunarEclipse,
                            'Eclipses',
                            Icons.nightlight_round,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            EventType.conjunction,
                            'Conjunctions',
                            Icons.merge_rounded,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            EventType.issFlyover,
                            'ISS',
                            Icons.satellite_alt_rounded,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Events List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: _filteredEvents.length,
                  itemBuilder: (context, idx) {
                    return _buildEventCard(_filteredEvents[idx], theme);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(EventType? type, String label, IconData icon) {
    final isActive = _activeFilter == type;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isActive
              ? AppColors.primaryAccent.withOpacity(0.35)
              : AppColors.glassBackground,
          border: Border.all(
            color: isActive
                ? AppColors.primaryAccent
                : AppColors.glassBorder.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? AppColors.highlight : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? AppColors.highlight : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(AstronomyEvent event, ThemeData theme) {
    final daysUntil = event.startTime.difference(DateTime.now()).inDays;
    final hoursUntil = event.startTime.difference(DateTime.now()).inHours;
    final String timeUntil = daysUntil > 0
        ? 'In $daysUntil day${daysUntil > 1 ? "s" : ""}'
        : 'In ${hoursUntil}h';

    final Color typeColor = _getEventColor(event.type);
    final IconData typeIcon = _getEventIcon(event.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: GlassContainer(
        borderColor: typeColor.withOpacity(0.2),
        borderWidth: 1.0,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: typeColor.withOpacity(0.15),
                  ),
                  child: Icon(typeIcon, color: typeColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.name, style: theme.textTheme.titleMedium),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: typeColor.withOpacity(0.15),
                            ),
                            child: Text(
                              _eventTypeName(event.type),
                              style: TextStyle(
                                fontSize: 10,
                                color: typeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            event.difficulty,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Time until countdown badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.secondaryAccent.withOpacity(0.15),
                    border: Border.all(
                      color: AppColors.secondaryAccent.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    timeUntil,
                    style: TextStyle(
                      color: AppColors.secondaryAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              event.description,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 12),

            // Metadata Row
            Row(
              children: [
                _buildEventMeta(
                  Icons.schedule_rounded,
                  'Peak: ${event.peakTime}',
                  theme,
                ),
                const SizedBox(width: 16),
                _buildEventMeta(
                  Icons.visibility_rounded,
                  '${event.visibilityScore.toStringAsFixed(0)}% visible',
                  theme,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Expandable detailed info
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Scientific Details',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.secondaryAccent,
                ),
              ),
              iconColor: AppColors.secondaryAccent,
              collapsedIconColor: AppColors.textMuted,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    event.detailedDescription,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),

            // Notification toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d, y — h:mm a').format(event.startTime),
                  style: theme.textTheme.labelMedium,
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      final idx = _events.indexWhere((e) => e.id == event.id);
                      if (idx != -1) {
                        _events[idx] = _events[idx].copyWith(
                          isNotificationSet: !_events[idx].isNotificationSet,
                        );
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          event.isNotificationSet
                              ? 'Reminder cancelled for ${event.name}'
                              : 'Reminder set for ${event.name}',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(
                        event.isNotificationSet
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        color: event.isNotificationSet
                            ? AppColors.highlight
                            : AppColors.textMuted,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        event.isNotificationSet
                            ? 'Reminder On'
                            : 'Set Reminder',
                        style: TextStyle(
                          fontSize: 11,
                          color: event.isNotificationSet
                              ? AppColors.highlight
                              : AppColors.textMuted,
                          fontWeight: event.isNotificationSet
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventMeta(IconData icon, String label, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }

  Color _getEventColor(EventType type) {
    switch (type) {
      case EventType.meteorShower:
        return Colors.teal;
      case EventType.solarEclipse:
        return AppColors.highlight;
      case EventType.lunarEclipse:
        return Colors.deepOrangeAccent;
      case EventType.planetaryAlignment:
        return AppColors.secondaryAccent;
      case EventType.issFlyover:
        return AppColors.success;
      case EventType.conjunction:
        return AppColors.primaryAccent;
    }
  }

  IconData _getEventIcon(EventType type) {
    switch (type) {
      case EventType.meteorShower:
        return Icons.blur_on_rounded;
      case EventType.solarEclipse:
        return Icons.wb_sunny_rounded;
      case EventType.lunarEclipse:
        return Icons.nightlight_round;
      case EventType.planetaryAlignment:
        return Icons.linear_scale_rounded;
      case EventType.issFlyover:
        return Icons.satellite_alt_rounded;
      case EventType.conjunction:
        return Icons.merge_rounded;
    }
  }

  String _eventTypeName(EventType type) {
    switch (type) {
      case EventType.meteorShower:
        return 'METEOR SHOWER';
      case EventType.solarEclipse:
        return 'SOLAR ECLIPSE';
      case EventType.lunarEclipse:
        return 'LUNAR ECLIPSE';
      case EventType.planetaryAlignment:
        return 'ALIGNMENT';
      case EventType.issFlyover:
        return 'ISS FLYOVER';
      case EventType.conjunction:
        return 'CONJUNCTION';
    }
  }
}
