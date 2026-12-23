import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/router/app_router.dart';

class InviteLandingScreen extends StatelessWidget {
  const InviteLandingScreen({super.key, required this.referralCode});
  final String referralCode;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rider invitation')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GlassCard(
          child: Column(
            children: [
              const Icon(Icons.groups, color: Colors.orange, size: 48),
              const Text(
                'Friend referral redemption is unavailable in this build. Squad codes can be checked against saved squads.',
              ),
              if (referralCode.isNotEmpty)
                SelectableText(referralCode, maxLines: 2),
              FilledButton(
                onPressed: () => context.push(AppRoutes.squads),
                child: const Text('Open squads'),
              ),
              TextButton(
                onPressed: () => context.push(AppRoutes.friends),
                child: const Text('Riding friends'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
