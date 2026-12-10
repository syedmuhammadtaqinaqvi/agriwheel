import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static String get fontFamily => GoogleFonts.poppins().fontFamily!;

  static TextStyle poppins({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextTheme textTheme = GoogleFonts.poppinsTextTheme().copyWith(
    titleLarge: poppins(fontSize: 21, fontWeight: FontWeight.w600),
    titleMedium: poppins(fontSize: 17, fontWeight: FontWeight.w500),
    bodyMedium: poppins(fontSize: 13.5),
    bodySmall: poppins(fontSize: 11.5),
    labelLarge: poppins(fontSize: 13.5, fontWeight: FontWeight.w500),
  );
}