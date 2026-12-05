import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/library_controller.dart';
import 'features/bookshelf/bookshelf_page.dart';

class TsukimiApp extends StatelessWidget {
  const TsukimiApp({super.key, required this.controller});

  final LibraryController controller;

  @override
  Widget build(BuildContext context) {
    return LibraryScope(
      controller: controller,
      child: MaterialApp(
        title: '月见书斋',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeAnimationDuration: const Duration(milliseconds: 320),
        themeAnimationCurve: Curves.easeOutCubic,
        locale: const Locale('zh', 'CN'),
        supportedLocales: const [
          Locale('zh', 'CN'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const BookshelfPage(),
      ),
    );
  }
}
