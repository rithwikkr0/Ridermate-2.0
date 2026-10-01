import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/errors/result.dart';
import '../utils/phone_number_utils.dart';

/// RiderMate 2.0 — Real Android Native Emergency Call Service
/// Directly initiates an emergency call via Android CALL_PHONE intent through MethodChannel.
class EmergencyCallService {
  final MethodChannel _channel;

  const EmergencyCallService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.ridermate/telephony');

  /// Directly places a phone call using Android native CALL_PHONE intent.
  ///
  /// Verifies/requests CALL_PHONE permission, normalizes the contact phone number,
  /// and initiates the call without pretending a dialer screen is placing a call.
  Future<Result<bool>> placeCall(String phoneNumber) async {
    final normalized = PhoneNumberUtils.normalize(phoneNumber);
    if (!PhoneNumberUtils.isValid(normalized)) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number'),
      );
    }

    // 1. Verify/Request CALL_PHONE permission
    try {
      final status = await Permission.phone.status;
      if (status.isPermanentlyDenied) {
        return Result.failure(
          const PermissionError(
            'Call permission is permanently denied. Please enable it in Settings.',
            code: 'permanently_denied',
          ),
        );
      }

      if (!status.isGranted) {
        final reqStatus = await Permission.phone.request();
        if (reqStatus.isPermanentlyDenied) {
          return Result.failure(
            const PermissionError(
              'Call permission is permanently denied. Please enable it in Settings.',
              code: 'permanently_denied',
            ),
          );
        }
        if (!reqStatus.isGranted) {
          return Result.failure(
            const PermissionError(
              'Call permission was denied.',
              code: 'permission_denied',
            ),
          );
        }
      }
    } catch (_) {
      // In testing environments or platforms without permission_handler implementation,
      // allow fallback to MethodChannel execution
    }

    // 2. Invoke native telephony MethodChannel to execute Intent.ACTION_CALL
    try {
      final bool? success = await _channel.invokeMethod<bool>(
        'makeCall',
        {'phoneNumber': normalized},
      );
      if (success == true) {
        return Result.success(true);
      }
      return Result.failure(const UnknownError('Unable to start call'));
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED' || e.code == 'SECURITY_EXCEPTION') {
        return Result.failure(
          const PermissionError(
            'Call permission was denied.',
            code: 'permission_denied',
          ),
        );
      } else if (e.code == 'NO_TELEPHONY' || e.code == 'NO_DIALER') {
        return Result.failure(
          const UnknownError(
            'Device cannot place phone calls',
            code: 'no_telephony',
          ),
        );
      } else if (e.code == 'INVALID_NUMBER') {
        return Result.failure(
          const ValidationError('Invalid emergency phone number'),
        );
      } else {
        return Result.failure(
          UnknownError('Unable to start call: ${e.message ?? e.code}', code: e.code),
        );
      }
    } catch (e) {
      return Result.failure(UnknownError('Unable to start call: $e'));
    }
  }
}
