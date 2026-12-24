import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/features/settings/screens/privacy_security_screen.dart';

void main() {
  testWidgets('PrivacySecurityScreen avoids dead switches and fake confirmation text', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacySecurityScreen()));
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Local only — not published'), findsOneWidget);

    await tester.tap(find.text('Two-Factor Authentication'));
    await tester.pump();
    expect(find.text('Two-Factor Authentication is unavailable in local-only mode.'), findsOneWidget);
    expect(find.textContaining('configured and up to date'), findsNothing);
  });
}
