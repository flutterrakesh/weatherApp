import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeService {
  final _isDark = false.obs;
  ThemeMode get themeMode => _isDark.value ? ThemeMode.dark : ThemeMode.light;
  bool get isDark => _isDark.value;

  void toggleTheme() {
    _isDark.value = !_isDark.value;
    // To update app (GetMaterialApp reads ThemeService().themeMode only at build),
    // call Get.changeThemeMode:
    Get.changeThemeMode(_isDark.value ? ThemeMode.dark : ThemeMode.light);
  }
}

final appPrimary = Colors.indigo;

class AppTheme {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.indigo,
    scaffoldBackgroundColor: const Color(0xFFF8F5FF),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black87),
      titleTextStyle: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w600),
    ),
    textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.black87)),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B1020),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
    ),
    textTheme: const TextTheme(bodyLarge: TextStyle(color: Colors.white70)),
  );
}
