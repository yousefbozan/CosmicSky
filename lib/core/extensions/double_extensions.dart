extension DoubleExtensions on double {
  String toMagnitude() {
    if (this < 0) return '${toStringAsFixed(1)}';
    return '+${toStringAsFixed(1)}';
  }

  String toDegrees() {
    return '${toStringAsFixed(2)}°';
  }

  String toDistance() {
    if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}k km';
    }
    return '${toStringAsFixed(0)} km';
  }

  String toLightYears() {
    return '${toStringAsFixed(2)} ly';
  }
}
