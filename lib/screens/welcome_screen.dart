import 'package:flutter/material.dart';
import '../core/store.dart';
import '../core/theme.dart';
import 'join_request_tab.dart';
import 'login_screen.dart';

/// الصفحة التعريفية العامة للموقع، دون افتراض نشاطات لم ينشرها النادي.
class WelcomeScreen extends StatelessWidget {
  final MemberStore store;
  const WelcomeScreen({super.key, required this.store});

  void _login(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  void _register(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (context) => Scaffold(
    appBar: AppBar(title: const Text('إنشاء حساب')),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760),
      child: JoinRequestTab(store: store, createAccount: true, onSwitchToLogin: () => _login(context))))),
  )));

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      body: SafeArea(child: SingleChildScrollView(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: narrow ? 20 : 44, vertical: 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              ClipOval(child: Image.asset('assets/images/logo.png', width: 52, height: 52)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('نادي رواد الاقتصاد', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.ink)),
                Text('ECONOMICS PIONEERS CLUB', style: TextStyle(fontSize: 9, color: AppColors.muted, letterSpacing: 1.3)),
              ])),
              TextButton(onPressed: () => _login(context), child: const Text('تسجيل الدخول')),
            ]),
            const SizedBox(height: 24),
            Container(padding: EdgeInsets.all(narrow ? 20 : 36), decoration: BoxDecoration(
              gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withValues(alpha: .4)),
              boxShadow: [BoxShadow(color: AppColors.ink.withValues(alpha: .04), blurRadius: 10, offset: const Offset(0, 3))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('مَسَاحَةٌ لِلْمَعْرِفَةِ وَالْمُبَادَرَة', style: TextStyle(color: AppColors.goldSoft, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Text('أفكار اليوم،\nريادة الغد.', style: TextStyle(color: Colors.white, fontSize: narrow ? 28 : 42, height: 1.35, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650), child: const Text(
                  'نادي رواد الاقتصاد مساحة طلابية تجمع المهتمين بالاقتصاد وريادة الأعمال، لتبادل المعرفة وتطوير الأفكار والمشاركة في أنشطة النادي.',
                  style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.65))),
                const SizedBox(height: 25),
                Wrap(spacing: 12, runSpacing: 12, children: [
                  FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: AppColors.goldSoft, foregroundColor: AppColors.plum, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                    onPressed: () => _register(context), icon: const Icon(Icons.person_add_alt_1), label: const Text('إنشاء حساب وملء الاستبيان')),
                  OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                    onPressed: () => _login(context), icon: const Icon(Icons.login), label: const Text('تسجيل الدخول')),
                ]),
              ])),
            const SizedBox(height: 28),
            const Text('نلتقي لنفكّر ونصنع الأثر', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ink)),
            const Text('مجالات تجمع أعضاء النادي حول المعرفة والتعاون والمبادرة.', style: TextStyle(fontSize: 16, color: AppColors.muted)),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (context, constraints) {
              final width = constraints.maxWidth < 680 ? constraints.maxWidth : (constraints.maxWidth - 24) / 3;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                _Feature(width: width, icon: Icons.auto_stories_outlined, title: 'المعرفة الاقتصادية', description: 'مساحة لتبادل الأفكار وتوسيع الأفق الاقتصادي.'),
                _Feature(width: width, icon: Icons.lightbulb_outline_rounded, title: 'الأفكار والمبادرات', description: 'شارك أفكارك وطوّرها مع مجتمع النادي.'),
                _Feature(width: width, icon: Icons.groups_outlined, title: 'الأنشطة والتواصل', description: 'تابع منشورات النادي وابقَ على تواصل مع الأعضاء.'),
              ]);
            }),
            const SizedBox(height: 36),
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
              child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 18, runSpacing: 12, children: [
                const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('اكتشف نشاطات النادي', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                  Text('تصفّح المنشورات والأنشطة المنشورة في بوابة الزوار.', style: TextStyle(color: AppColors.muted)),
                ]),
                OutlinedButton.icon(onPressed: () => store.enterGuestMode(), icon: const Icon(Icons.arrow_back_rounded), label: const Text('تصفّح النشاطات')),
              ])),
            const SizedBox(height: 36),
            const Center(child: Text('نادي رواد الاقتصاد  •  EPC', style: TextStyle(color: AppColors.muted))),
          ])),
      )))),
    );
  }
}
class _Feature extends StatelessWidget {
  final double width; final IconData icon; final String title, description;
  const _Feature({required this.width, required this.icon, required this.title, required this.description});
  @override Widget build(BuildContext context) => SizedBox(width: width, child: Container(
    padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: AppColors.gold, size: 28), const SizedBox(height: 15),
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 4),
      Text(description, style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.6)),
    ])));
}
