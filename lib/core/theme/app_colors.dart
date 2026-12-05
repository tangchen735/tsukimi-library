import 'package:flutter/material.dart';

/// Low-saturation lavender, warm cream and a little tea-rose.
/// Every colour is intentionally muted so long reading sessions feel calm.
class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFF8F3EC);
  static const Color creamDeep = Color(0xFFF1E8DD);
  static const Color paper = Color(0xFFFFFCF7);
  static const Color milk = Color(0xFFFFF8F0);

  static const Color lavender = Color(0xFFA996C9);
  static const Color lavenderDeep = Color(0xFF7D6A9C);
  static const Color lavenderInk = Color(0xFF615277);
  static const Color lavenderSoft = Color(0xFFE8DFF1);
  static const Color lavenderMist = Color(0xFFF1EBF7);

  static const Color blush = Color(0xFFE8C7C0);
  static const Color blushSoft = Color(0xFFF6E6E1);
  static const Color sage = Color(0xFFB7C8B3);
  static const Color sageSoft = Color(0xFFE5EDE2);
  static const Color gold = Color(0xFFC6A96F);

  static const Color ink = Color(0xFF4A4356);
  static const Color inkSoft = Color(0xFF7A7288);
  static const Color inkFaint = Color(0xFFA59DAF);
  static const Color line = Color(0xFFE4DCEA);

  static const Color danger = Color(0xFFAD7379);

  static const Color night = Color(0xFF1C1824);
  static const Color nightPaper = Color(0xFF272130);
  static const Color nightText = Color(0xFFE8DED1);

  static const Color glassTint = Color(0x80FFFFFF);
  static const Color shadow = Color(0x1F77658F);

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFBF6EF),
      Color(0xFFF5EDF5),
      Color(0xFFF8F2E9),
    ],
    stops: [0.0, 0.52, 1.0],
  );

  static const LinearGradient lavenderGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDCD0EC), Color(0xFFEFE6F4)],
  );

  static const LinearGradient creamGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFCF7), Color(0xFFF4EBDD)],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x1477658F),
      blurRadius: 28,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x0AFFFFFF),
      blurRadius: 2,
      offset: Offset(0, -1),
    ),
  ];

  static const List<BoxShadow> liftedShadow = [
    BoxShadow(
      color: Color(0x1C68567F),
      blurRadius: 36,
      offset: Offset(0, 18),
    ),
  ];

  static const List<Color> coverPalettes = [
    Color(0xFFB7A5D4),
    Color(0xFFD6B8B0),
    Color(0xFFAFC2AA),
    Color(0xFFC2B4D8),
    Color(0xFFD8C6A8),
    Color(0xFFA9B9C9),
  ];
}
