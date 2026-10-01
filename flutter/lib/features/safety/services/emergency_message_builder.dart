import 'package:intl/intl.dart';

/// RiderMate 2.0 — Centralized Emergency Message Builder
/// Creates ONE canonical emergency distress message used across SMS, WhatsApp, and SOS dispatch.
class EmergencyMessageBuilder {
  /// Builds the single canonical emergency message containing:
  /// - Rider name
  /// - Emergency wording
  /// - Current local timestamp
  /// - Current GPS latitude/longitude & Google Maps location URL if coordinates are available
  /// - "Location unavailable" if GPS is unavailable
  static String build({
    required String riderName,
    required double? latitude,
    required double? longitude,
    required DateTime timestamp,
  }) {
    final hasValidGps = latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90.0 &&
        latitude <= 90.0 &&
        longitude >= -180.0 &&
        longitude <= 180.0 &&
        !(latitude == 0.0 && longitude == 0.0);

    final String locationSection;
    if (hasValidGps) {
      final latStr = latitude.toStringAsFixed(6);
      final lngStr = longitude.toStringAsFixed(6);
      locationSection =
          'https://maps.google.com/?q=$latStr,$lngStr\nCoordinates: $latStr, $lngStr';
    } else {
      locationSection = 'Location unavailable';
    }

    final localTime = timestamp.toLocal();
    final timeStr = DateFormat('dd MMM yyyy, hh:mm a').format(localTime);
    final resolvedRiderName =
        riderName.trim().isNotEmpty ? riderName.trim() : 'Rider';

    return '''RIDERMATE EMERGENCY ALERT

Rider: $resolvedRiderName

I may need emergency assistance.

Location:
$locationSection

Time:
$timeStr

Please contact me immediately.''';
  }
}
