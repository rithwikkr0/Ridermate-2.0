import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/memory_controller.dart';

class CollectionsHubScreen extends StatefulWidget {
  const CollectionsHubScreen({super.key});
  @override
  State<CollectionsHubScreen> createState() => _CollectionsState();
}

class _CollectionsState extends State<CollectionsHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final id =
          context.read<AuthController>().currentUser?.id ?? 'default_user';
      context.read<MemoryController>().loadMemories(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MemoryController>();
    final id =
        context.watch<AuthController>().currentUser?.id ?? 'default_user';
    final all = state.memories.where((e) => e.userId == id);
    return Scaffold(
      appBar: AppBar(title: const Text('Collections')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.memoryState == MemoryState.loading)
              const LinearProgressIndicator()
            else if (state.memoryState == MemoryState.error)
              ListTile(
                title: const Text('Could not load memories'),
                trailing: TextButton(
                  onPressed: () => state.loadMemories(id),
                  child: const Text('Retry'),
                ),
              )
            else ...[
              if (all.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Save a photo or note to start your collection.'),
                ),
              for (final r in [
                ('All memories', 'All', Icons.collections_outlined, all.length),
                (
                  'With rides',
                  'Rides',
                  Icons.route_outlined,
                  all.where((e) => e.rideId != null).length,
                ),
                (
                  'With location',
                  'Location',
                  Icons.location_on_outlined,
                  all
                      .where((e) => e.latitude != null && e.longitude != null)
                      .length,
                ),
              ])
                ListTile(
                  leading: Icon(r.$3),
                  title: Text(r.$1),
                  trailing: Text(r.$4.toString()),
                  onTap: () => context.push(
                    Uri(
                      path: AppRoutes.mediaGallery,
                      queryParameters: {'filter': r.$2},
                    ).toString(),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.add),
              onPressed: () {
                state.resetDraft();
                context.push(AppRoutes.createMemory);
              },
              label: const Text('Add memory'),
            ),
          ],
        ),
      ),
    );
  }
}
