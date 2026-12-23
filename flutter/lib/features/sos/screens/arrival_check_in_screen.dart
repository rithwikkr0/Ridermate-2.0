import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../safety/controllers/arrival_check_in.dart';
import '../../safety/controllers/sos_controller.dart';

class ArrivalCheckInScreen extends StatefulWidget {
  const ArrivalCheckInScreen({super.key});

  @override
  State<ArrivalCheckInScreen> createState() => _ArrivalCheckInScreenState();
}

class _ArrivalCheckInScreenState extends State<ArrivalCheckInScreen> {
  String? _contactId;
  int _minutes = 30;

  Future<void> _run(Future<void> action) async {
    try {
      await action;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this check-in. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    final controller = sos.arrivalCheckIn;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final item = controller.current;
        final selected = sos.contacts.any((c) => c.id == _contactId)
            ? _contactId
            : sos.primaryContact?.id;
        return Scaffold(
          appBar: AppBar(title: const Text('Arrival check-in')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Check-ins stay on this phone. Remote contact notifications are unavailable.',
              ),
              const SizedBox(height: 20),
              if (item != null && item.active) ...[
                Text(
                  item.status == ArrivalStatus.scheduled
                      ? 'Expected arrival'
                      : 'Check-in overdue. Confirm arrival or extend the time.',
                ),
                Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatTimeOfDay(TimeOfDay.fromDateTime(item.eta.toLocal())),
                ),
                if (item.status == ArrivalStatus.overdue)
                  const Text(
                    'The grace period is five minutes after the expected arrival. No message is sent automatically.',
                  ),
                if (item.canShareMissedCheckIn(DateTime.now()))
                  OutlinedButton(
                    onPressed: () => _run(() async {
                      final result = await sos.openMissedCheckInDraft();
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(result)));
                      }
                    }()),
                    child: const Text('Open missed check-in SMS draft'),
                  ),
                FilledButton(
                  onPressed: () =>
                      _run(controller.finish(ArrivalStatus.arrived)),
                  child: const Text('I arrived'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      _run(controller.extend(const Duration(minutes: 15))),
                  child: const Text('Extend by 15 minutes'),
                ),
                TextButton(
                  onPressed: () =>
                      _run(controller.finish(ArrivalStatus.cancelled)),
                  child: const Text('Cancel check-in'),
                ),
              ] else ...[
                if (item?.status == ArrivalStatus.arrived)
                  const Text('Arrival confirmed on this phone.'),
                if (item?.status == ArrivalStatus.cancelled)
                  const Text('Check-in cancelled.'),
                if (item?.status == ArrivalStatus.arrived ||
                    item?.status == ArrivalStatus.cancelled)
                  const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selected,
                  decoration: const InputDecoration(
                    labelText: 'Trusted contact',
                  ),
                  items: sos.contacts
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _contactId = value),
                ),
                if (sos.contacts.isEmpty)
                  TextButton(
                    onPressed: () => context.push('/sos/contacts'),
                    child: const Text('Add a trusted contact'),
                  ),
                DropdownButtonFormField<int>(
                  initialValue: _minutes,
                  decoration: const InputDecoration(
                    labelText: 'Expected arrival in',
                  ),
                  items: [10, 15, 30, 45, 60, 90, 120]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text('$value minutes'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _minutes = value ?? _minutes),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: selected == null
                      ? null
                      : () => _run(
                          controller.schedule(
                            selected,
                            DateTime.now().add(Duration(minutes: _minutes)),
                          ),
                        ),
                  child: const Text('Set arrival check-in'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
