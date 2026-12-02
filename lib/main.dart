import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api/api_client.dart';
import 'core/api/response_cache.dart';
import 'core/notifications/notification_service.dart';
import 'core/offline/offline_providers.dart';
import 'core/offline/offline_store.dart';
import 'core/offline/offline_sync.dart';
import 'core/theme/theme.dart';
import 'core/providers/api_providers.dart';
import 'core/providers/app_providers.dart';
import 'core/providers/cached_provider.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Timezone data and the notification channel. Cheap, offline, and it has to
  // be done before anything tries to schedule a reminder.
  await NotificationService.instance.init();

  final prefs = await SharedPreferences.getInstance();
  final apiClient = await ApiClient.create();
  final responseCache = await ResponseCache.create();
  final offlineStore = await OfflineStore.create();
  // Wake the backend early so the first real request does not hit a cold start.
  apiClient.warmUp();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiClientProvider.overrideWithValue(apiClient),
        responseCacheProvider.overrideWithValue(responseCache),
        offlineStoreProvider.overrideWithValue(offlineStore),
      ],
      child: const TestFlowApp(),
    ),
  );
}

class TestFlowApp extends ConsumerStatefulWidget {
  const TestFlowApp({super.key});

  @override
  ConsumerState<TestFlowApp> createState() => _TestFlowAppState();
}

class _TestFlowAppState extends ConsumerState<TestFlowApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // After the first frame: touching a provider during build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onForeground());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onForeground();
  }

  /// Reminder copy is chosen when a notification is *scheduled*, not when it
  /// fires, so the queue goes stale the moment the student's state changes.
  /// Rebuilding it on every foreground is what keeps tonight's message true.
  ///
  /// The outbox is flushed here too. The connectivity stream catches a
  /// connection returning while the app is open, but not one that returned
  /// while it was closed - which is the common case, since a student who lost
  /// signal usually puts the phone away.
  void _onForeground() {
    ref.read(notificationsProvider.notifier).markOpened();
    ref.read(offlineSyncProvider.notifier).flush();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'TestFlow',
      debugShowCheckedModeBanner: false,
      // Light only (RULE.md UI-11): the redesign has no dark mode.
      themeMode: ThemeMode.light,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
