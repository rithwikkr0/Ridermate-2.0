import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/core/widgets/rm_bottom_nav.dart';

void main() {
  testWidgets('Four destination compact navigation golden', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 90);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: RepaintBoundary(
            key: const ValueKey('navigation'),
            child: RiderNavigation(index: 0, select: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('navigation')),
      matchesGoldenFile('goldens/rider_nav_compact.png'),
    );
  });
}
