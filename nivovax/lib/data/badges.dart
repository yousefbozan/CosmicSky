import 'package:flutter/material.dart';

class BadgeData {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final Color color;

  const BadgeData({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
  });
}

const List<BadgeData> allBadges = [
  BadgeData(
    id: 'gece_kusu',
    title: 'Gece Kuşu',
    description: 'Gece 00:00 - 06:00 arası 50+ sayfa okudu.',
    emoji: '🦉',
    color: Color(0xFF6366F1), // Indigo
  ),
  BadgeData(
    id: 'kitap_kurdu',
    title: 'Kitap Kurdu',
    description: 'Son 30 günde 4+ kitap bitirdi.',
    emoji: '🐛',
    color: Color(0xFF10B981), // Emerald
  ),
  BadgeData(
    id: 'sosyal_okur',
    title: 'Sosyal Okur',
    description: 'Alıntıları 10+ beğeni aldı.',
    emoji: '💬',
    color: Color(0xFFF59E0B), // Amber
  ),
  BadgeData(
    id: 'haftanin_okuru',
    title: 'Haftanın Okuru',
    description: 'Son 7 günde 100+ sayfa okudu.',
    emoji: '🏆',
    color: Color(0xFFE11D48), // Rose
  ),
  BadgeData(
    id: 'haftanin_filozofu',
    title: 'Haftanın Filozofu',
    description: 'Son 7 günde 2+ alıntı paylaştı.',
    emoji: '🧠',
    color: Color(0xFF8B5CF6), // Violet
  ),
];

BadgeData? getBadgeById(String id) {
  try {
    return allBadges.firstWhere((b) => b.id == id);
  } catch (_) {
    return null;
  }
}
