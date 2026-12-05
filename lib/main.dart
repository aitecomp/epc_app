import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'dart:async';

import 'core/activity_notifier.dart';
import 'core/chat_unread.dart';
import 'core/cloud_sync.dart';
import 'core/notifications.dart';
import 'core/push_notifications.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'screens/guest_shell.dart';
import 'screens/leader_shell.dart';
import 'screens/activity_detail_screen.dart';
import 'screens/login_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/member_shell.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> openActivity(String id) async {
  if (id == 'chat') { ChatUnread.openRequested.value++; return; }
  if (CloudSync.enabled) await CloudSync.syncNow(MemberStore.instance);
  if (MemberStore.instance.sessionReg == null) return;
  final matches = MemberStore.instance.activities.where((a) => a.id == id);
  if (matches.isEmpty) return;
  navigatorKey.currentState?.push(MaterialPageRoute(
    builder: (_) => ActivityDetailScreen(activity: matches.first),
  ));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // عرض من الحافة إلى الحافة مع شفافية شريطي الحالة والتنقّل
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  ));

  // عرض الواجهة فوراً؛ لا ننتظر الشبكة أو صلاحيات الإشعارات قبل أول إطار.
  Notifications.onActivityTap = (id) { unawaited(openActivity(id)); };
  runApp(const EpcApp());
  unawaited(_initializeServices());
}

final ValueNotifier<bool> startupFailed = ValueNotifier(false);
bool _initializing = false;
Future<void> _initializeServices() async {
  if (_initializing) return;
  _initializing = true;
  startupFailed.value = false;
  try {
    await MemberStore.instance.init().timeout(const Duration(seconds: 10));
    unawaited(Notifications.init().timeout(const Duration(seconds: 12)).then((_) {
      final launchId = Notifications.launchActivityId;
      if (launchId != null && launchId.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(openActivity(launchId)));
      }
    }).catchError((Object e) { debugPrint('Notifications initialization: $e'); }));
    unawaited(PushNotifications.init());
    if (CloudSync.enabled) unawaited(CloudSync.syncNow(MemberStore.instance));
    startBackgroundSync();
  } catch (e) {
    debugPrint('Startup initialization: $e');
    startupFailed.value = true;
  } finally {
    _initializing = false;
  }
}

/// مزامنة دورية خفيفة كل دقيقة (تحديث النشاطات والإشعارات)
void startBackgroundSync() {
  if (!CloudSync.enabled) return;
  Timer.periodic(const Duration(seconds: 60), (_) async {
    if (MemberStore.instance.sessionReg == null) return;
    await CloudSync.syncNow(MemberStore.instance);
    await ActivityNotifier.scheduleUpcoming(MemberStore.instance);
  });
}

class EpcApp extends StatelessWidget {
  const EpcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'نادي رواد الاقتصاد — EPC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const RootGate(),
      routes: {'/gate': (_) => const RootGate()},
    );
  }
}

class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> with WidgetsBindingObserver {
  final MemberStore _store = MemberStore.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store.addListener(_onChange);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.removeListener(_onChange);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && CloudSync.enabled) {
      unawaited(CloudSync.syncNow(_store));
    }
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    await _store.logout();
  }

  @override
  Widget build(BuildContext context) {
    if (!_store.ready) {
      return ValueListenableBuilder<bool>(
        valueListenable: startupFailed,
        builder: (context, failed, _) => failed
          ? Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('تعذّر فتح البيانات المحلية.'),
              TextButton(onPressed: _initializeServices, child: const Text('إعادة المحاولة')),
            ])))
          : const _SplashScreen(),
      );
    }
    final reg = _store.sessionReg;
    if (reg == null) {
      if (_store.isGuestSession) {
        return GuestShell(store: _store, onExitGuest: () => _store.exitGuestMode());
      }
      return kIsWeb ? WelcomeScreen(store: _store) : const LoginScreen();
    }
    if (_store.isLeaderSession) {
      return LeaderShell(store: _store, onLogout: _logout);
    }
    final member = _store.currentMember;
    if (member == null) {
      // جلسة لغير موجود (حُذف العضو) — نعيد الدخول
      WidgetsBinding.instance.addPostFrameCallback((_) => _store.logout());
      return const _SplashScreen();
    }
    return MemberShell(store: _store, member: member, onLogout: _logout);
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.headerGradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(color: AppColors.goldSoft, strokeWidth: 2.6),
              ),
              SizedBox(height: 18),
              Text('نادي رواد الاقتصاد',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('ECONOMICS PIONEERS CLUB',
                  style: TextStyle(color: AppColors.goldSoft, fontSize: 9, letterSpacing: 1.8)),
            ],
          ),
        ),
      ),
    );
  }
}
