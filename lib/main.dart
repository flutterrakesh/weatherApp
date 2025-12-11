import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myweather/ui/feed_screen.dart';
import 'package:myweather/ui/themes/theme_service.dart';
import 'controllers/weather_controller.dart';

void main() {
  runApp(WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller so theme toggle is available
    Get.put(WeatherController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fancy Weather (GetX)',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeService().themeMode, // default
      home: HomeScreen(),
    );
  }
}
