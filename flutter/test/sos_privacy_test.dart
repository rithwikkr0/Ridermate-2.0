import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ridermate/features/safety/models/sos_event_model.dart';
import 'package:ridermate/features/safety/repositories/emergency_repository.dart';
import 'package:ridermate/features/safety/services/emergency_sync_service.dart';

class _UnusedRepository extends Fake implements EmergencyRepository {}

void main() {
  test('Local SOS must not send HTTP or report cloud success by default', () async {
    var attempts = 0;
    final service = EmergencySyncService(
      repository: _UnusedRepository(),
      httpClient: MockClient((request) async {
        attempts++;
        return http.Response('{}', 200);
      }),
    );
    final result = await service.syncSosEvent(
      SosEventModel(id: 'test', userId: 'test', startedAt: DateTime.utc(2026)),
    );
    expect(attempts, 0);
    expect(result.isSuccess, isFalse);
  });
}
