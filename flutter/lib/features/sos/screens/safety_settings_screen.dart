import '../../safety/services/sos_dispatch.dart';
import '../../safety/models/emergency_contact_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../safety/controllers/sos_controller.dart';

class SafetySettingsScreen extends StatelessWidget {
  const SafetySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    final prefs = sos.options;
    final test = prefs['test'] != false;
    Widget setting(String key, String title, {bool initial = false}) =>
        SwitchListTile(
          title: Text(title),
          value: prefs[key] ?? initial,
          onChanged: (value) => sos.configure(key, value),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Safety settings')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(
            title: const Text('Manage trusted contacts'),
            onTap: () => context.push('/sos/contacts'),
          ),
          Text(
            test
                ? 'Test mode · No alerts will be sent'
                : 'LIVE MODE · Alerts can reach contacts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            personalNumber(sos.primaryContact?.phoneNumber ?? '') == null
                ? 'Add or select a valid primary contact'
                : 'Primary · ${sos.primaryContact!.name}',
          ),
          if (!['sms', 'call', 'whatsapp'].any((key) => prefs[key] == true))
            const Text('All automatic channels are off.'),
          SwitchListTile(
            value: test,
            title: const Text('Emergency test mode'),
            subtitle: const Text(
              'Turning this off enables real actions for selected channels.',
            ),
            onChanged: (v) => sos.configure('test', v),
          ),
          setting('sms', 'Automatic SMS'),
          for (final c in sos.contacts.where((c) => !c.isPrimary))
            CheckboxListTile(
              title: Text('Also SMS ${c.name}'),
              value: prefs['skip_${c.id}'] != true,
              onChanged: (v) => sos.configure('skip_${c.id}', v != true),
            ),
          setting('whatsapp', 'WhatsApp · primary only'),
          Text(
            backend.isEmpty
                ? 'WhatsApp · CONFIGURATION REQUIRED'
                : 'Requires sign-in, provider setup and recipient opt-in',
          ),
          if (backend.startsWith('https://') && prefs['whatsapp'] == true)
            OutlinedButton(
              onPressed: () async {
                if (sos.transport.connected(sos.currentUserId)) {
                  sos.transport.disconnect();
                  await sos.configure('whatsapp', false);
                  return;
                }
                final owner = sos.currentUserId;
                String email = '', password = '';
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('RiderMate backend sign-in'),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Use an existing account at $backend. Sign in again after restart or expiry.',
                          ),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Backend email',
                            ),
                            onChanged: (v) => email = v.trim(),
                          ),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Password',
                            ),
                            obscureText: true,
                            onChanged: (v) => password = v,
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sign in'),
                      ),
                    ],
                  ),
                );
                if (ok != true || owner != sos.currentUserId) return;
                final linked = await sos.transport.connect(
                  owner,
                  email,
                  password,
                );
                if (!context.mounted || owner != sos.currentUserId) return;
                if (linked) {
                  await sos.configure('whatsapp', true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Backend sign-in unavailable. Check account and connection.',
                      ),
                    ),
                  );
                }
              },
              child: Text(
                sos.transport.connected(sos.currentUserId)
                    ? 'Disconnect backend'
                    : 'Sign in for WhatsApp',
              ),
            ),
          setting('call', 'Direct call · primary'),
          setting('location', 'Share location pin', initial: true),
          setting('name', 'Include rider name', initial: true),
          setting('vehicle', 'Include vehicle if available'),
          const Readiness(),
          const Text(
            'Instant SOS cannot be cancelled. Accidental taps may send real alerts.',
          ),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: sos.preferredCountdownSeconds,
            decoration: const InputDecoration(labelText: 'SOS countdown'),
            items: [0, 5, 10, 15]
                .map(
                  (seconds) => DropdownMenuItem(
                    value: seconds,
                    child: Text(
                      seconds == 0
                          ? 'Instant · no cancellation'
                          : '$seconds seconds',
                    ),
                  ),
                )
                .toList(),
            onChanged: (seconds) async {
              if (seconds != null) await sos.setCountdownSeconds(seconds);
            },
          ),
          ExpansionTile(
            title: const Text('Message preview'),
            children: [Text(sos.preview)],
          ),
          ListTile(
            title: const Text('Emergency history'),
            onTap: () => context.push('/safety/history'),
          ),
          ListTile(
            title: const Text('Handlebar SOS button'),
            onTap: () => context.push('/safety/handlebar'),
          ),
          ListTile(
            title: const Text('Arrival check-in'),
            onTap: () => context.push('/safety/arrival'),
          ),
          const ListTile(
            title: Text('Experimental motion detection'),
            subtitle: Text(
              'Automatic contact alerts are disabled. Phone motion, changes in GPS speed and optional bike motion are proposed inputs.',
            ),
          ),
        ],
      ),
    );
  }
}

class Readiness extends StatefulWidget {
  const Readiness({super.key});
  @override
  State<Readiness> createState() => _ReadinessState();
}

class _ReadinessState extends State<Readiness> with WidgetsBindingObserver {
  Map info = {};
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final data = await bridge.invokeMapMethod('ready');
      if (mounted) setState(() => info = data ?? {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    final p = sos.options;
    final sims = List<int>.from(info['sims'] ?? []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SMS permission · ${info['sms'] == true ? 'granted' : 'missing'}\nCall permission · ${info['call'] == true ? 'granted' : 'missing'}\n${info['airplane'] == true
              ? 'Airplane mode on'
              : sims.isEmpty
              ? 'SIM unavailable or phone permission missing'
              : 'Active SIMs · ${sims.length}'}',
        ),
        if (sims.isNotEmpty)
          DropdownButton<int>(
            isExpanded: true,
            value: sims.contains(p['sim']) ? p['sim'] : -1,
            items: [
              const DropdownMenuItem(
                value: -1,
                child: Text('System SMS default'),
              ),
              for (final sim in sims)
                DropdownMenuItem(
                  value: sim,
                  child: Text('SMS subscription $sim'),
                ),
            ],
            onChanged: (v) => sos.configure('sim', v),
          ),
        if (p['sim'] != null && p['sim'] != -1 && !sims.contains(p['sim']))
          const Text('Selected SIM unavailable. Choose again.'),
        if (info['default'] == -1 && (p['sim'] ?? -1) == -1)
          const Text('Select an SMS subscription.'),
        const Text(
          'Calls use Android’s voice SIM settings. Carrier service and delivery are unverified.',
        ),
        OutlinedButton(
          onPressed: () async {
            try {
              await bridge.invokeMethod('setup', {
                'permissions': [
                  if (p['sms'] == true) 'android.permission.SEND_SMS',
                  if (p['call'] == true) 'android.permission.CALL_PHONE',
                  if (p['sms'] == true || p['call'] == true)
                    'android.permission.READ_PHONE_STATE',
                  if (p['location'] != false) ...[
                    'android.permission.ACCESS_COARSE_LOCATION',
                    'android.permission.ACCESS_FINE_LOCATION',
                  ],
                ],
              });
            } catch (_) {}
            await refresh();
          },
          child: const Text('Set up permissions'),
        ),
      ],
    );
  }
}
