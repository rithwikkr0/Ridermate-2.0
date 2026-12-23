import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../safety/controllers/sos_controller.dart';

class EmergencyTrackingScreen extends StatelessWidget {
  const EmergencyTrackingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    final event = sos.currentSosEvent;
    Widget action(String label, Future<String> Function() open) =>
        OutlinedButton(
          onPressed: () async {
            final result = await open();
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(result)));
            }
          },
          child: Text(label),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency SOS')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (event == null)
              const Text('No current alert.')
            else ...[
              Text(
                sos.dispatching
                    ? 'Dispatching · actions cannot be recalled'
                    : sos.outcome,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (sos.simulation)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'TEST MODE  ·  Countdown complete\nLocation → SMS → WhatsApp → Call\nNo live actions. Disabled channels are skipped.',
                    ),
                  ),
                ),
              if (sos.historyError) const Text('History could not be saved.'),
              for (final line in event.contactAttempts.skip(1))
                ListTile(title: Text(line)),
              if (!sos.dispatching) ...[
                if (!sos.simulation) ...[
                  const Text(
                    'Manual options · Check status first to avoid sending twice. Opening the dialer does not confirm connection.',
                  ),
                  action('Open SMS draft', sos.dispatchSmsOnly),
                  action('Open WhatsApp draft', sos.dispatchWhatsAppOnly),
                  action('Open phone dialer', sos.dispatchCallOnly),
                  action(
                    'Open India emergency dialer · 112',
                    () => sos.dispatchCallOnly(overridePhone: '112'),
                  ),
                ],
                TextButton(
                  onPressed: () => context.push('/safety/settings'),
                  child: const Text('Emergency SOS settings'),
                ),
                Text(event.message),
                FilledButton(
                  onPressed: () async {
                    await sos.resolveEmergency();
                    if (context.mounted) context.pop();
                  },
                  child: const Text('Close alert · I’m safe'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
