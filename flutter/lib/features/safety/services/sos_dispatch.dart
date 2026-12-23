import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/emergency_contact_model.dart';

const bridge = MethodChannel('ridermate/sos');
const backend = String.fromEnvironment('SOS_API_ORIGIN');

class SosTransport {
  String? _token, _local, _cloud;
  int _generation = 0;
  bool connected(String owner) => _local == owner && _token != null;
  void disconnect() {
    _generation++;
    _token = _local = _cloud = null;
  }

  Future<bool> connect(String owner, String email, String password) async {
    if (!backend.startsWith('https://') || owner == 'user_guest') return false;
    disconnect();
    final session = _generation;
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse('$backend/api/v1/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200 || session != _generation) return false;
      final data = jsonDecode(response.body);
      _cloud = data['user']['id'] as String;
      _token = data['access_token'] as String;
      _local = owner;
      return true;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  Future<String?> status(String owner, String event) async {
    if (!backend.startsWith('https://')) return null;
    if (!connected(owner)) return null;
    final token = _token;
    final client = http.Client();
    try {
      final result = await client
          .get(
            Uri.parse('$backend/api/v1/safety/whatsapp/status/$event'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 2));
      if (result.statusCode == 200) {
        return jsonDecode(result.body)['status'] as String;
      }
    } catch (_) {
    } finally {
      client.close();
    }
    return null;
  }

  Future<String> send(String channel, Map<String, dynamic> request) async {
    if (channel != 'whatsapp') {
      return await bridge.invokeMethod<String>(channel, request) ??
          'Unavailable';
    }
    if (!backend.startsWith('https://')) return 'Not configured';
    if (!connected(request['owner'])) return 'Not configured';
    final token = _token;
    if (DateTime.now().millisecondsSinceEpoch >= request['deadline']) {
      return 'Unavailable';
    }
    final client = http.Client();
    try {
      final response = await client
          .post(
            Uri.parse('$backend/api/v1/safety/whatsapp'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'event': request['id'],
              'phone': request['phone'],
              'message': request['message'],
              'owner': _cloud,
            }),
          )
          .timeout(const Duration(milliseconds: 1600));
      if (response.statusCode == 401) {
        disconnect();
        return "Unavailable";
      }
      if (response.statusCode == 403 || response.statusCode == 503) {
        return 'Not configured';
      }
      if (response.statusCode >= 500) return 'Outcome unknown';
      if (response.statusCode != 200) return 'Failed';
      return jsonDecode(response.body)['status'] as String;
    } finally {
      client.close();
    }
  }
}

class Dispatch {
  Dispatch(
    this.transport,
    this.options,
    this.contacts,
    this.owner,
    this.id,
    this.message,
  );
  final SosTransport transport;
  final Map<String, dynamic> options;
  final List<EmergencyContact> contacts;
  final String owner, id, message;
  final states = <String, String>{};
  bool get demo => options['test'] != false;
  String get outcome {
    if (demo) return 'Simulation only. No contact reached.';
    final values = states.values.where((v) => v != 'Not attempted');
    final any = values.any(
      (s) => ['Submitted', 'Initiated', 'Sent', 'Delivered'].contains(s),
    );
    if (!any) {
      return values.contains('Outcome unknown')
          ? 'Dispatch attempted. No contact confirmed.'
          : 'Failed. No contact reached.';
    }
    return values.any(
          (s) => [
            'Failed',
            'Unavailable',
            'Not configured',
            'Outcome unknown',
          ].contains(s),
        )
        ? 'Partial failure'
        : 'Dispatch attempted';
  }

  Future<void> run(bool Function() active, void Function() changed) async {
    final primary = contacts.where((c) => c.isPrimary).firstOrNull;
    final numbers = <String>{};
    for (final c in [
      ?primary,
      ...contacts.where((c) => !c.isPrimary && options['skip_${c.id}'] != true),
    ]) {
      final n = personalNumber(c.phoneNumber);
      if (n != null) numbers.add(n);
    }
    final main = primary == null ? null : personalNumber(primary.phoneNumber);
    final sms = numbers.toList();
    for (final channel in ['sms', 'whatsapp', 'call']) {
      if (!active()) return;
      final label = {
        'sms': 'SMS',
        'whatsapp': 'WhatsApp',
        'call': 'Call',
      }[channel]!;
      if (options[channel] != true) {
        states[label] = 'Not attempted';
        continue;
      }
      final destinations = channel == 'sms' ? sms : [?main];
      if (destinations.isEmpty) {
        states[label] = 'Unavailable';
        continue;
      }
      final limit = Duration(milliseconds: channel == 'whatsapp' ? 1900 : 1100);
      final deadline = DateTime.now().add(limit).millisecondsSinceEpoch;
      await Future.wait(
        destinations.asMap().entries.map((entry) async {
          final key = channel == 'sms' ? 'SMS ${entry.key + 1}' : label;
          if (demo) {
            states[key] = 'Simulated';
            return;
          }
          states[key] = 'Attempting';
          changed();
          try {
            states[key] = await transport
                .send(channel, {
                  'phone': entry.value,
                  'id': channel == 'sms' ? '$id-${entry.key}' : id,
                  'message': message,
                  'owner': owner,
                  'sim': channel == 'sms' ? options['sim'] : null,
                  'deadline': deadline,
                })
                .timeout(limit);
          } on TimeoutException {
            states[key] = 'Outcome unknown';
          } on PlatformException {
            states[key] = 'Unavailable';
          } catch (_) {
            states[key] = 'Unavailable';
          }
        }),
      );
      if (active()) changed();
    }
  }
}
