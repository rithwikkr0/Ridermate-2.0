import 'package:url_launcher/url_launcher.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/errors/result.dart';
import '../utils/phone_number_utils.dart';
import 'emergency_message_builder.dart';

/// RiderMate 2.0 — Real Android Emergency SMS & WhatsApp Dispatch Service
class EmergencySmsService {
  const EmergencySmsService();

  /// Generates the canonical emergency distress message using the central builder.
  String buildEmergencyMessage({
    required String riderName,
    String? riderPhone,
    required double? latitude,
    required double? longitude,
    required DateTime timestamp,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
    double? rideDistanceKm,
    Duration? rideDuration,
  }) {
    return EmergencyMessageBuilder.build(
      riderName: riderName,
      latitude: latitude,
      longitude: longitude,
      timestamp: timestamp,
    );
  }

  /// Dispatches SMS distress message to [phoneNumber] via native SMS composer.
  /// The draft is prefilled and the contact is selected so the user can verify before sending.
  Future<Result<bool>> sendSms(String phoneNumber, String message) async {
    final normalized = PhoneNumberUtils.normalize(phoneNumber);
    if (!PhoneNumberUtils.isValid(normalized)) {
      return Result.failure(const ValidationError('Invalid emergency phone number'));
    }

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: normalized,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    try {
      final launched = await launchUrl(
        smsUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return Result.success(true);
      }
      return Result.failure(const UnknownError('Failed to open SMS composer'));
    } catch (e) {
      return Result.failure(NetworkError('Failed to dispatch SMS alert: $e'));
    }
  }

  /// Dispatches WhatsApp distress message to [phoneNumber].
  /// Opens WhatsApp for the trusted contact with the emergency message prefilled.
  /// If WhatsApp is not installed, returns a clear fallback error without crashing.
  Future<Result<bool>> sendWhatsApp(String phoneNumber, String message) async {
    final normalized = PhoneNumberUtils.normalize(phoneNumber);
    if (!PhoneNumberUtils.isValid(normalized)) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number for WhatsApp'),
      );
    }

    // Extract digits only for WhatsApp (E.164 without '+')
    var waDigits = normalized.replaceAll(RegExp(r'\D'), '');
    // Ensure Indian numbers have 91 country code prefix for WhatsApp
    if (waDigits.length == 10) {
      waDigits = '91$waDigits';
    }
    if (waDigits.length < 7) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number for WhatsApp'),
      );
    }

    final encodedMsg = Uri.encodeComponent(message);
    final Uri waUri = Uri.parse('whatsapp://send?phone=$waDigits&text=$encodedMsg');
    final Uri waMeUri = Uri.parse('https://wa.me/$waDigits?text=$encodedMsg');

    try {
      final canLaunch = await canLaunchUrl(waUri);
      if (!canLaunch) {
        return Result.failure(
          const UnknownError(
            'WhatsApp is not installed on this device',
            code: 'whatsapp_not_installed',
          ),
        );
      }

      final launched = await launchUrl(
        waUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return Result.success(true);
      }

      // Fallback to wa.me if custom scheme does not launch
      try {
        final fallbackLaunched = await launchUrl(
          waMeUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (fallbackLaunched) return Result.success(true);
      } catch (_) {}

      return Result.failure(const UnknownError('Failed to open WhatsApp'));
    } catch (e) {
      return Result.failure(
        NetworkError('Failed to launch WhatsApp distress message: $e'),
      );
    }
  }
}
