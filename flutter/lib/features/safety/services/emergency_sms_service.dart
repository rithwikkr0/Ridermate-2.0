import 'package:url_launcher/url_launcher.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/errors/result.dart';

/// RiderMate 2.0 — Real Android Emergency SMS & WhatsApp Dispatch Service
class EmergencySmsService {
  const EmergencySmsService();

  String alert(
    String name,
    DateTime time, {
    double? lat,
    double? lon,
    DateTime? captured,
    String? vehicle,
    bool share = true,
  }) {
    final location = !share
        ? 'Sharing off'
        : lat == null || lon == null
        ? 'Location unavailable'
        : 'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lon.toStringAsFixed(6)}';
    return [
      'EMERGENCY SOS - RiderMate',
      '',
      '$name has activated an emergency alert and may need immediate assistance.',
      '',
      'Location: $location',
      if (share && captured != null)
        'Location updated: ${captured.toUtc().toIso8601String()}',
      'Time: ${time.toUtc().toIso8601String()}',
      if (vehicle != null && vehicle.isNotEmpty) 'Vehicle: $vehicle',
      '',
      'Please contact the rider immediately.',
    ].join('\n');
  }

  /// Generates distress message with live location link, rider identity, and emergency contact details
  String buildEmergencyMessage({
    required String riderName,
    String? riderPhone,
    required double? latitude,
    required double? longitude,
    required DateTime timestamp,
    DateTime? locationTimestamp,
    bool lastKnown = false,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
    double? rideDistanceKm,
    Duration? rideDuration,
  }) {
    final String locationUrl = (latitude != null && longitude != null)
        ? 'https://maps.google.com/?q=${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}'
        : 'Location unavailable';

    final buffer = StringBuffer()
      ..writeln('🚨 RIDERMATE EMERGENCY DISTRESS ALERT 🚨')
      ..writeln(
        'IN AN EMERGENCY! Please call or contact me immediately using the details below.',
      )
      ..writeln()
      ..writeln('👤 Rider: $riderName');

    if (riderPhone != null && riderPhone.isNotEmpty) {
      buffer.writeln('📞 Rider Phone: $riderPhone');
    }

    final label = lastKnown ? 'Last-known location pin' : 'Location pin';
    buffer.writeln('$label: $locationUrl');
    if (latitude != null && longitude != null) {
      buffer.writeln(
        '🗺 Coordinates: ${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}',
      );
    }
    if (locationTimestamp != null && latitude != null && longitude != null) {
      buffer.writeln(
        'Location captured (UTC): ${locationTimestamp.toUtc().toIso8601String()}',
      );
    }
    buffer.writeln(
      'Message prepared (UTC): ${timestamp.toUtc().toIso8601String()}',
    );

    if (emergencyContactName != null && emergencyContactName.isNotEmpty) {
      buffer.writeln(
        '🆘 Emergency Contact: $emergencyContactName (${emergencyContactRelationship ?? "Contact"}) $emergencyContactPhone',
      );
    }

    if (rideDistanceKm != null && rideDistanceKm > 0) {
      buffer.writeln(
        '🏍 Ride Distance: ${rideDistanceKm.toStringAsFixed(1)} km',
      );
    }

    buffer.writeln();
    buffer.write(
      '⚡ Please check on me or notify emergency responders immediately.',
    );

    return buffer.toString();
  }

  /// Dispatches SMS distress message to [phoneNumber] via native draft SMS.
  Future<Result<bool>> sendSms(String phoneNumber, String message) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number'),
      );
    }

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: cleaned,
      query: 'body=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        smsUri,
        mode: LaunchMode.externalApplication,
      );
      return Result.success(launched);
    } catch (e) {
      return Result.failure(NetworkError('Failed to dispatch SMS alert: $e'));
    }
  }

  /// Dispatches WhatsApp distress message to [phoneNumber].
  Future<Result<bool>> sendWhatsApp(String phoneNumber, String message) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.isEmpty) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number for WhatsApp'),
      );
    }

    final encodedMsg = Uri.encodeComponent(message);
    final Uri waUri = Uri.parse(
      'whatsapp://send?phone=$cleaned&text=$encodedMsg',
    );

    try {
      final launched = await launchUrl(
        waUri,
        mode: LaunchMode.externalApplication,
      );
      return Result.success(launched);
    } catch (e) {
      return Result.failure(
        NetworkError('Failed to launch WhatsApp distress message: $e'),
      );
    }
  }
}
