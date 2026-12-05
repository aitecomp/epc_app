import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:epc_app/core/store.dart';
import 'package:epc_app/core/theme.dart';
import 'package:epc_app/screens/welcome_screen.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    testWidgets('welcome screen and account survey render at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(theme: AppTheme.build(), home: WelcomeScreen(store: MemberStore.instance)));
      await tester.pumpAndSettle();
      expect(find.text('نادي رواد الاقتصاد'), findsOneWidget);
      final signup = find.text('إنشاء حساب وملء الاستبيان');
      expect(signup, findsOneWidget);
      await tester.ensureVisible(signup);
      await tester.tap(signup);
      await tester.pumpAndSettle();
      expect(find.text('إنشاء حساب'), findsWidgets);
      await tester.scrollUntilVisible(find.text('ما اهتماماتك ومجالاتك المفضلة؟ *'), 250, scrollable: find.byType(Scrollable).first);
      expect(find.text('ما اهتماماتك ومجالاتك المفضلة؟ *'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
