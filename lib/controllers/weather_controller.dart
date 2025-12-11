import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../services/weather_services.dart';
import '../ui/themes/theme_service.dart';

class WeatherController extends GetxController {
  final WeatherService _service = WeatherService();

  // Observables
  var isLoading = false.obs;
  var current = Rxn<Map<String, dynamic>>();
  var daily = <Map<String, dynamic>>[].obs;
  var locationName = ''.obs;
  var error = ''.obs;

  // For theme toggle convenience
  final ThemeService themeService = ThemeService();

  @override
  void onInit() {
    super.onInit();
    // Try fetch by GPS automatically
    fetchByLocation();
  }

  Future<void> fetchByLocation() async {
    try {
      isLoading.value = true;
      error.value = '';

      // Check permission (rest of the logic is fine)
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        error.value = 'Location permission denied. Please allow location permissions.';
        isLoading.value = false;
        return;
      }

      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

      // data now holds the CUSTOM Map: {'current': {...}, 'daily': [...]}
      final data = await _service.fetchOneCall(pos.latitude, pos.longitude);

      if (data == null) {
        error.value = 'Could not fetch weather data';
        isLoading.value = false;
        return;
      }

      final currentData = data['current'] as Map<String, dynamic>?;
      final dailyList = data['daily'] as List<Map<String, dynamic>>?;

      if (currentData == null || dailyList == null || dailyList.isEmpty) {
        error.value = 'No forecast data available';
        isLoading.value = false;
        return;
      }

      current.value = Map<String, dynamic>.from(currentData['main'] ?? {});
      current.value!['weather'] = currentData['weather'] ?? [];
      current.value!['wind_speed'] = currentData['wind']?['speed'] ?? 0;

      daily.value = dailyList;


      final locName = await _reverseGeocodeName(pos.latitude, pos.longitude);
      locationName.value = locName ?? (currentData['name'] ?? 'Your Location');

    } catch (e, st) {
      error.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchByCity(String city) async {
    if (city.trim().isEmpty) return;
    try {
      isLoading.value = true;
      final cityRes = await _service.fetchByCity(city);
      if (cityRes == null) {
        error.value = 'City not found';
        isLoading.value = false;
        return;
      }
      final lat = cityRes['coord']['lat'];
      final lon = cityRes['coord']['lon'];

      final data = await _service.fetchOneCall(lat.toDouble(), lon.toDouble());

      if (data == null) {
        error.value = 'Could not fetch weather';
        isLoading.value = false;
        return;
      }

      final currentData = data['current'] as Map<String, dynamic>?;
      final dailyList = data['daily'] as List<Map<String, dynamic>>?;

      if (currentData == null || dailyList == null || dailyList.isEmpty) {
        error.value = 'No forecast data available';
        isLoading.value = false;
        return;
      }


      current.value = Map<String, dynamic>.from(currentData['main'] ?? {});
      current.value!['weather'] = currentData['weather'] ?? [];
      current.value!['wind_speed'] = currentData['wind']?['speed'] ?? 0;

      locationName.value = cityRes['name'] ?? city;

      daily.value = dailyList;

    } catch (e) {
      error.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  String formatTemp(dynamic t) {
    if (t == null) return '-';
    if (t is num) return t.toStringAsFixed(0);
    return t.toString();
  }

  String dayLabelFromTimestamp(int dt) {
    final d = DateTime.fromMillisecondsSinceEpoch(dt * 1000);
    return DateFormat.E().format(d); // Mon, Tue...
  }

  Future<String?> _reverseGeocodeName(double lat, double lon) async {

    return null;
  }
}
