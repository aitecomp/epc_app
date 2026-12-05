import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:epc_app/core/store.dart';
import 'package:epc_app/core/theme.dart';
import 'package:epc_app/screens/member_form_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await MemberStore.instance.init();
  });
  testWidgets('leader can save profile without rejecting their own registration number', (tester) async {
    final store = MemberStore.instance;
    final leader = store.leaderMember;
    await tester.pumpWidget(MaterialApp(theme: AppTheme.build(), home: Builder(builder: (context) =>
      Scaffold(body: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
        MemberFormScreen(member: leader, leaderMode: true))), child: const Text('open'))))));
    await tester.tap(find.text('open')); await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('حفظ التعديلات'), 400, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('حفظ التعديلات')); await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(store.hasCustomLeaderProfile, isTrue);
  });
  test('duplicate checks exclude same member but reserve leader number', () async {
    final store = MemberStore.instance;
    final m = Member(id:'id1', firstName:'A', lastName:'B', specialization:'X', level:'L1', year:'2026/2027', regNumber:'12345', password:'pass');
    await store.saveMember(m);
    expect(store.regExists('12345', ignoreId:'id1'), isFalse);
    expect(store.regExists('12345', ignoreId:'id2'), isTrue);
    expect(store.regExists(store.leaderReg), isTrue);
    expect(store.regExists(store.leaderReg, editingLeader:true), isFalse);
  });
}
