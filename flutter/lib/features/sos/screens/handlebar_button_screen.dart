import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';

import '../../safety/controllers/sos_controller.dart';

class HandlebarButtonScreen extends StatelessWidget {
  const HandlebarButtonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SosController>().handlebarButton;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Handlebar SOS button')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              controller.connected ? 'Connected' : 'Disconnected',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Text(
              'Optional bench accessory. Phone-only SOS is always available. '
              'A button acknowledgement confirms receipt by this phone.',
            ),
            if (controller.result != null) Text(controller.result!),
            if (controller.pairedId == null) ...[
              FilledButton(
                onPressed: controller.busy ? null : controller.scan,
                child: const Text('Scan for a button'),
              ),
              StreamBuilder<List<ScanResult>>(
                stream: FlutterBluePlus.scanResults,
                builder: (context, snapshot) => Column(
                  children: (snapshot.data ?? [])
                      .map(
                        (result) => ListTile(
                          title: Text(
                            result.device.platformName.isEmpty
                                ? 'RiderMate button'
                                : result.device.platformName,
                          ),
                          subtitle: Text(result.device.remoteId.str),
                          onTap: controller.busy
                              ? null
                              : () => controller.pair(result.device),
                        ),
                      )
                      .toList(),
                ),
              ),
            ] else ...[
              OutlinedButton(
                onPressed: controller.busy || controller.connected
                    ? null
                    : controller.reconnect,
                child: const Text('Reconnect'),
              ),
              FilledButton(
                onPressed: controller.busy || !controller.connected
                    ? null
                    : controller.test,
                child: const Text('Send bench test'),
              ),
              TextButton(
                onPressed: controller.busy ? null : controller.forget,
                child: const Text('Forget button'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
