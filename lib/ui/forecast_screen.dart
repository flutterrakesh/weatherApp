import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/weather_controller.dart';

class ForecastScreen extends StatelessWidget {
  ForecastScreen({super.key});

  final WeatherController ctrl = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('7-Day Forecast'),
      ),
      body: Obx(() {
        if (ctrl.daily.isEmpty) {
          return const Center(child: Text('No forecast data'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final day = ctrl.daily[index];
            final dt = day['dt'];
            final min = day['temp']['min'];
            final max = day['temp']['max'];
            final List? weatherList = day['weather'];

            // 2. Safely get the weather Map (the first element), or null if the list is empty/null
            final Map<String, dynamic>? weather = (weatherList != null && weatherList.isNotEmpty)
                ? weatherList[0] as Map<String, dynamic>
                : null;

            // 3. Extract icon and description defensively using the null-aware operator (?.)
            final icon = weather?['icon'] ?? '01d';
            final desc = weather?['description'] ?? 'Details unavailable';
            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Image.network('https://openweathermap.org/img/wn/$icon@2x.png'),
                title: Text(ctrl.dayLabelFromTimestamp(dt)),
                subtitle: Text(desc),
                trailing: Text('${max.toStringAsFixed(0)}° / ${min.toStringAsFixed(0)}°'),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: ctrl.daily.length,
        );
      }),
    );
  }
}
