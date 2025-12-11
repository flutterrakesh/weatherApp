import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myweather/ui/themes/weather_card.dart';
import '../controllers/weather_controller.dart';
import 'forecast_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WeatherController ctrl = Get.find();

    final cityCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather (Fancy)'),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(ctrl.themeService.isDark ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: () => ctrl.themeService.toggleTheme(),
          )
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (ctrl.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ctrl.error.value.isNotEmpty) {
            return Center(child: Text(ctrl.error.value));
          }

          final current = ctrl.current.value;
          final daily = ctrl.daily;

          return Column(
            children: [
              // top search & location text
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: InputDecoration(
                          hintText: 'Enter city name',
                          filled: true,
                          fillColor: Get.theme.scaffoldBackgroundColor.withOpacity(0.7),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () async {
                              await ctrl.fetchByCity(cityCtrl.text);
                              FocusScope.of(context).unfocus();
                            },
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: () => ctrl.fetchByLocation(),
                    )
                  ],
                ),
              ),

              // animated gradient background with main card
              Expanded(
                child: Stack(
                  children: [
                    // Animated background gradient
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _bgColorsForCurrent(current, context),
                        ),
                      ),
                    ),

                    // content
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // location & current
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ctrl.locationName.value.isEmpty ? 'Your Location' : ctrl.locationName.value,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${ctrl.formatTemp(current?['temp'])}°',
                                    style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    current != null ? (current['weather'][0]['description'] ?? '') : '',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              )
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Fancy card
                          WeatherCard(current: current),

                          const SizedBox(height: 12),

                          // Forecast list preview
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('7-Day Forecast', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              // TextButton(
                              //   onPressed: () => Get.to(() => ForecastScreen()),
                              //   child: const Text('View All'),
                              // )
                            ],
                          ),
                          SizedBox(height: 15,),
                          SizedBox(
                            height: 120,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                final day = ctrl.daily[index];
                                final dt = day['dt'];
                                final min = day['temp']['min'];
                                final max = day['temp']['max'];
                                final icon = day['weather']?[0]?['icon'] ?? "01d";
                                return Container(
                                  width: 90,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(ctrl.dayLabelFromTimestamp(dt), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      Image.network('https://openweathermap.org/img/wn/$icon@2x.png', width: 50),
                                      const SizedBox(height: 6),
                                      Text('${max.toStringAsFixed(0)}° / ${min.toStringAsFixed(0)}°', style: const TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemCount: ctrl.daily.length >= 7 ? 7 : ctrl.daily.length,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  List<Color> _bgColorsForCurrent(Map<String, dynamic>? current, BuildContext context) {
    if (current == null) {
      // fallback
      return [Colors.blue.shade300, Colors.indigo.shade700];
    }
    final weather = (current['weather'][0]['main'] ?? '').toString().toLowerCase();
    if (weather.contains('rain') || weather.contains('drizzle')) {
      return [Colors.indigo.shade700, Colors.blueGrey.shade900];
    } else if (weather.contains('cloud')) {
      return [Colors.blueGrey.shade400, Colors.blueGrey.shade900];
    } else if (weather.contains('snow')) {
      return [Colors.blue.shade200, Colors.blueGrey.shade700];
    } else if (weather.contains('clear')) {
      return [Colors.orange.shade300, Colors.deepOrange.shade700];
    } else {
      return [Colors.indigo.shade300, Colors.indigo.shade700];
    }
  }
}
