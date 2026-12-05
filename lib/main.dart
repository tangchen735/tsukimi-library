import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/database.dart';
import 'data/library_controller.dart';
import 'data/repositories/novel_repository.dart';
import 'data/services/app_storage.dart';
import 'data/services/import_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlay);

  try {
    final isar = await AppDatabase.open();
    final storage = await AppStorage.open();
    final repository = NovelRepository(isar);
    final importService = ImportService(
      storage: storage,
      repository: repository,
    );
    final controller = LibraryController(
      repository: repository,
      importService: importService,
      storage: storage,
    );
    await controller.initialize();
    runApp(TsukimiApp(controller: controller));
  } catch (error, stackTrace) {
    debugPrint('月见书斋启动失败: $error\n$stackTrace');
    runApp(StartupErrorApp(message: '$error'));
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_stories_outlined,
                  size: 44,
                  color: AppColors.lavenderDeep,
                ),
                const SizedBox(height: 18),
                const Text(
                  '书页没能打开',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '本地数据库初始化失败。请确认系统时间正常，然后重新打开应用。',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
