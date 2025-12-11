import 'package:flutter/material.dart';

class AppTheme {
  // Light / pastel focused theme
  static const Color primaryColor = Color(0xFF6C7AE0); // soft indigo
  static const Color secondaryColor = Color(0xFF8FE3D6); // soft teal
  static const Color backgroundColor = Color(0xFFF7FAFF); // very light blue
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFB00020);

  static ThemeData lightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        brightness: Brightness.light,
        error: errorColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF263238),
        elevation: 1,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        color: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class ColorTags {
  static const List<Map<String, dynamic>> colors = [
    {'name': 'Yellow', 'color': Color(0xFFFFEB3B)},
    {'name': 'Blue', 'color': Color(0xFF2196F3)},
    {'name': 'Green', 'color': Color(0xFF4CAF50)},
    {'name': 'Red', 'color': Color(0xFFF44336)},
    {'name': 'Purple', 'color': Color(0xFF9C27B0)},
    {'name': 'Orange', 'color': Color(0xFFFF9800)},
    {'name': 'Pink', 'color': Color(0xFFE91E63)},
    {'name': 'Cyan', 'color': Color(0xFF00BCD4)},
  ];

  static Color getColor(String colorName) {
    final color = colors.firstWhere(
      (c) => c['name'].toString().toLowerCase() == colorName.toLowerCase(),
      orElse: () => colors[0],
    );
    return color['color'] as Color;
  }

  static String getColorName(Color color) {
    final colorEntry = colors.firstWhere(
      (c) => c['color'] == color,
      orElse: () => colors[0],
    );
    return colorEntry['name'].toString();
  }
}
