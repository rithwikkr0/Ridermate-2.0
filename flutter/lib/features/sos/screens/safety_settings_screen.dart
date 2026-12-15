import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../safety/controllers/sos_controller.dart';

class SafetySettingsScreen extends StatelessWidget {
  const SafetySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Safety Settings')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(
            title: const Text('Trusted contacts'),
            onTap: () => context.push('/sos/contacts'),
          ),
          DropdownButtonFormField<int>(
            initialValue: sos.preferredCountdownSeconds,
            decoration: const InputDecoration(labelText: 'SOS countdown'),
            items: [5, 10, 15]
                .map(
                  (seconds) => DropdownMenuItem(
                    value: seconds,
                    child: Text('$seconds seconds'),
                  ),
                )
                .toList(),
            onChanged: (seconds) async {
              if (seconds != null) await sos.setCountdownSeconds(seconds);
            },
          ),
          const ListTile(
            title: Text('Call, SMS and WhatsApp'),
            subtitle: Text(
              'RiderMate opens the selected app. Confirm sending or place the call there.',
            ),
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
