import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFFE6F4F1);
  static const Color primaryAccent = Color(0xFF6AB5A4);
  static const Color secondaryAccent = Color(0xFFF7F2E8);
  static const Color actionButton = Color(0xFFA3D9A5);
  static const Color highlightInfo = Color(0xFFE9E6F7);
  static const Color textPrimary = Color(0xFF2F2F2F);
  static const Color textSecondary = Color(0xFF6B7280);
}

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.background,
  primaryColor: AppColors.primaryAccent,
  colorScheme: ColorScheme.light(
    primary: AppColors.primaryAccent,
    secondary: AppColors.secondaryAccent,
    background: AppColors.background,
    surface: Colors.white,
  ),
  textTheme: GoogleFonts.nunitoTextTheme().copyWith(
    bodyLarge: GoogleFonts.nunito(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: GoogleFonts.nunito(
      color: AppColors.textSecondary,
    ),
    titleLarge: GoogleFonts.poppins(
      color: AppColors.primaryAccent,
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ),
    labelLarge: GoogleFonts.inter(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.background,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.primaryAccent),
    titleTextStyle: GoogleFonts.poppins(
      color: AppColors.primaryAccent,
      fontWeight: FontWeight.bold,
      fontSize: 20,
    ),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: AppColors.actionButton,
    foregroundColor: AppColors.textPrimary,
  ),
  cardColor: AppColors.secondaryAccent,
  drawerTheme: DrawerThemeData(
    backgroundColor: AppColors.secondaryAccent,
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: AppColors.primaryAccent,
    unselectedItemColor: AppColors.textSecondary,
  ),
); 