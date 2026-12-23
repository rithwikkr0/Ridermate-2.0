import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  static const faq = {
    'How do I start a ride?':
        'Choose Start ride on Home and allow location access. Pause when stopped. End the ride and confirm to save it.',
    'Where are my rides?':
        'Open Ride history on Home. Saved locally means the record is on this device. Cloud sync is unconfirmed.',
    'Can I ride offline?':
        'GPS can record without internet. Map tiles and new directions may be unavailable.',
    'How do I test SOS?':
        'Keep test mode on and check for SOS · TEST. Tap once to start the countdown. Choose Cancel SOS to stop it. Test mode sends no alerts.',
    'Does the app detect crashes?':
        'Automatic crash detection has not been validated on the road. Do not rely on it for emergency assistance.',
    'How can I report a problem?':
        'Record the build number from About and steps to reproduce. Share them with your testing coordinator. Leave out contact details and locations.',
  };
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Help and support')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in faq.entries)
            ExpansionTile(
              title: Text(e.key),
              childrenPadding: const EdgeInsets.all(16),
              children: [Text(e.value)],
            ),
        ],
      ),
    ),
  );
}
