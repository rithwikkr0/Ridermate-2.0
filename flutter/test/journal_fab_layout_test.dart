import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ridermate/core/errors/result.dart';
import 'package:ridermate/core/router/app_router.dart';
import 'package:ridermate/core/services/location_service.dart';
import 'package:ridermate/core/services/storage_service.dart';
import 'package:ridermate/core/widgets/rm_bottom_nav.dart';
import 'package:ridermate/core/widgets/rm_nav_controller.dart';
import 'package:ridermate/features/auth/controllers/auth_controller.dart';
import 'package:ridermate/features/auth/services/mock_auth_service.dart';
import 'package:ridermate/features/auth/services/session_service.dart';
import 'package:ridermate/features/memories/controllers/memory_controller.dart';
import 'package:ridermate/features/memories/models/memory_model.dart';
import 'package:ridermate/features/memories/repositories/memory_repository.dart';
import 'package:ridermate/features/memories/screens/journal_dashboard_screen.dart';

class EmptyJournalRepository implements MemoryRepository {
  @override
  Future<Result<List<MemoryModel>>> getMemories({
    required String userId,
  }) async => Result.success([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Add memory is above bottom navigation on a small screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final nav = RmNavController();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: RmNavScope(
              controller: nav,
              child: Stack(
                children: [
                  const JournalDashboardScreen(),
                  RmBottomNav(currentIndex: 2, onTap: (_) {}),
                ],
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.createMemory,
          builder: (_, _) => const Scaffold(body: Text('New memory')),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthController(
              MockAuthService(),
              MockSessionService(MockStorageService()),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => MemoryController(
              EmptyJournalRepository(),
              MockLocationService(),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final addMemory = find.byTooltip('Add ride memory');
    final bottomNav = find.byType(RmBottomNav);
    expect(
      tester.getRect(addMemory).bottom,
      lessThan(tester.getRect(bottomNav).top),
    );
    await tester.tap(addMemory);
    await tester.pumpAndSettle();
    expect(find.text('New memory'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    nav.dispose();
  });
}
