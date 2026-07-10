import 'package:flutter/material.dart';

class ArSkyObject {
  final String name;
  final String type;
  final double altitude;
  final double azimuth;
  final String visibilityStatus;
  final String beginnerExplanation;
  final String bestTime;
  final Color color;
  final IconData icon;

  const ArSkyObject({
    required this.name,
    required this.type,
    required this.altitude,
    required this.azimuth,
    required this.visibilityStatus,
    required this.beginnerExplanation,
    required this.bestTime,
    required this.color,
    required this.icon,
  });
}
