import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum ReaderSkin { rice, mist, night }

extension ReaderSkinLook on ReaderSkin {
  String get label {
    switch (this) {
      case ReaderSkin.rice:
        return '米白';
      case ReaderSkin.mist:
        return '雾紫';
      case ReaderSkin.night:
        return '夜读';
    }
  }

  bool get isDark => this == ReaderSkin.night;

  Color get background {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFFF8F2E8);
      case ReaderSkin.mist:
        return const Color(0xFFF2ECF6);
      case ReaderSkin.night:
        return AppColors.night;
    }
  }

  Color get surface {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFFFFFBF3);
      case ReaderSkin.mist:
        return const Color(0xFFF8F2FA);
      case ReaderSkin.night:
        return AppColors.nightPaper;
    }
  }

  Color get text {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFF453F4B);
      case ReaderSkin.mist:
        return const Color(0xFF474052);
      case ReaderSkin.night:
        return AppColors.nightText;
    }
  }

  Color get muted {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFF8F857C);
      case ReaderSkin.mist:
        return const Color(0xFF8B8198);
      case ReaderSkin.night:
        return const Color(0xFFA89BB5);
    }
  }

  Color get accent {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFF9B7F69);
      case ReaderSkin.mist:
        return AppColors.lavenderInk;
      case ReaderSkin.night:
        return const Color(0xFFCBB8E3);
    }
  }

  Color get divider {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFFE3D5C6);
      case ReaderSkin.mist:
        return const Color(0xFFE0D4EA);
      case ReaderSkin.night:
        return const Color(0xFF3C3346);
    }
  }

  Color get chromeTint {
    switch (this) {
      case ReaderSkin.rice:
        return const Color(0xFFF8F2E8);
      case ReaderSkin.mist:
        return const Color(0xFFF2ECF6);
      case ReaderSkin.night:
        return const Color(0xFF1C1824);
    }
  }
}
