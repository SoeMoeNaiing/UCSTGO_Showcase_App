import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/providers/showcase_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/rating/project_rating_screen.dart';
import 'features/marking/teacher_entry_screen.dart';
import 'features/teacher/teacher_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const TeacherApp(),
    ),
  );
}

final teacherRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const TeacherHomeScreen(),
      ),
      GoRoute(
        path: '/rating',
        builder: (context, state) => const ProjectRatingScreen(),
      ),
    ],
  );
});

class TeacherApp extends ConsumerStatefulWidget {
  const TeacherApp({super.key});

  @override
  ConsumerState<TeacherApp> createState() => _TeacherAppState();
}

class _TeacherAppState extends ConsumerState<TeacherApp>
    with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  static const Duration _pullCooldown = Duration(seconds: 60);
  Timer? _pollTimer;
  DateTime? _lastCatalogPull;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Retry sync on network restore — marks are saved locally and will
    // push automatically when wifi/mobile data comes back.
    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final hasNetwork = results.any((r) => r != ConnectivityResult.none);
      if (hasNetwork && mounted) {
        // ignore: avoid_print
        print('=== connectivity restored, syncing ===');
        _triggerSync();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_runSyncCycle(forcePull: true));
      _pollTimer = Timer.periodic(_pullCooldown, (_) {
        if (mounted) unawaited(_runSyncCycle(forcePull: false));
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(_runSyncCycle(forcePull: false));
    }
  }

  Future<void> _runSyncCycle({required bool forcePull}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final syncService = ref.read(sheetsSyncServiceProvider);
      if (!syncService.isConfigured) return;
      final now = DateTime.now();
      final cooldownElapsed = _lastCatalogPull == null ||
          now.difference(_lastCatalogPull!) >= _pullCooldown;
      if (forcePull || cooldownElapsed) {
        _lastCatalogPull = now;
        ref.invalidate(catalogSyncProvider);
        await ref.read(catalogSyncProvider.future);
      }
      await syncService.syncPending();
    } finally {
      _isSyncing = false;
    }
  }

  void _triggerSync() {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      container.read(sheetsSyncServiceProvider).syncPending();
    } catch (_) {}
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teacherName = ref.watch(teacherNameProvider);

    final teacherType = ref.watch(teacherTypeProvider);

    // Require BOTH name AND type to skip login.
    // Old sessions (pre-type-feature) have name in prefs but no type —
    // they must re-login once so the type gets saved.
    final isFullyLoggedIn = teacherName != null &&
        teacherName.isNotEmpty &&
        teacherType != null &&
        teacherType.isNotEmpty;

    if (!isFullyLoggedIn) {
      return MaterialApp(
        title: 'Judge Desk',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const TeacherEntryScreen(),
      );
    }

    final router = ref.watch(teacherRouterProvider);
    return MaterialApp.router(
      title: 'Judge Desk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
