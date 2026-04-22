import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const c1 = Color(0xFF0F2A1D);
  static const c2 = Color(0xFF375534);
  static const c3 = Color(0xFF6B9071);
  static const c4 = Color(0xFFAEC3B0);
  static const c5 = Color(0xFFE3EED4);
  static const white = Color(0xFFFFFFFF);
  static const bg = Color(0xFFF8FAF5);
  static const error = Color(0xFFB83232);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);

  // Priority
  static const urgent = Color(0xFFEF4444);
  static const high = Color(0xFFF97316);
  static const medium = Color(0xFFF59E0B);
  static const low = Color(0xFF6B9071);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.c1,
          primary: AppColors.c1,
          secondary: AppColors.c3,
          surface: AppColors.white,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.c1,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: AppColors.c4.withOpacity(0.3),
          titleTextStyle: GoogleFonts.plusJakartaSans(
            color: AppColors.c1,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: const IconThemeData(color: AppColors.c1),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.c1,
            foregroundColor: AppColors.c5,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
            elevation: 0,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.c2,
            side: BorderSide(color: AppColors.c4.withOpacity(0.5)),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.c4.withOpacity(0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.c4.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.c3, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          hintStyle: const TextStyle(color: AppColors.c4, fontSize: 14),
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.c4.withOpacity(0.3)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.c5,
          labelTextStyle: WidgetStateProperty.all(
            GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.c1);
            }
            return const IconThemeData(color: AppColors.c4);
          }),
        ),
        drawerTheme: const DrawerThemeData(backgroundColor: AppColors.c1),
        dividerTheme: DividerThemeData(color: AppColors.c4.withOpacity(0.2), thickness: 1),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: BorderSide.none,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
}

class K {
  // Ganti dengan URL Railway kamu setelah deploy:
  // static const baseUrl = 'https://YOUR_URL.up.railway.app/api';
  static const baseUrl = 'http://192.168.1.7:3001/api';

  static const Map<String, Color> priorityColor = {
    'urgent': AppColors.urgent,
    'high': AppColors.high,
    'medium': AppColors.medium,
    'low': AppColors.low,
  };

  static const Map<String, String> priorityLabel = {
    'urgent': 'Darurat',
    'high': 'Tinggi',
    'medium': 'Sedang',
    'low': 'Rendah',
  };

  static const Map<String, Color> statusColor = {
    'todo': Color(0xFF6B7280),
    'in_progress': Color(0xFF3B82F6),
    'completed': AppColors.success,
  };

  static const Map<String, String> statusLabel = {
    'todo': 'Belum Mulai',
    'in_progress': 'Dikerjakan',
    'completed': 'Selesai',
  };

  static const Map<String, Color> projectStatusColor = {
    'planning': Color(0xFF6B7280),
    'in_progress': Color(0xFF3B82F6),
    'completed': AppColors.success,
    'on_hold': AppColors.warning,
  };

  static const Map<String, String> projectStatusLabel = {
    'planning': 'Perencanaan',
    'in_progress': 'Dikerjakan',
    'completed': 'Selesai',
    'on_hold': 'Ditunda',
  };

  static const List<Color> projectColors = [
    Color(0xFF6B9071), Color(0xFF3B82F6), Color(0xFF8B5CF6),
    Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFFEC4899),
    Color(0xFF0F2A1D), Color(0xFF059669),
  ];
}
