import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'config/router/app_router.dart';
import 'config/theme/app_theme.dart';
import 'core/storage/hive_adapters.dart';
import 'core/storage/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  await initializeHiveAdapters();

  // Initialize services
  final hiveService = HiveService();
  await hiveService.init();

  runApp(
    ProviderScope(
      child: MyApp(hiveService: hiveService),
    ),
  );
}

class MyApp extends ConsumerWidget {
  final HiveService hiveService;

  const MyApp({
    Key? key,
    required this.hiveService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'CameraMonitor',
      theme: AppTheme.darkTheme,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
