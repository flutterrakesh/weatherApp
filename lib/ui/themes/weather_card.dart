import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final Map<String, dynamic>? current;
  const WeatherCard({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    if (current == null) {
      return const SizedBox.shrink();
    }

    final icon = current!['weather']?[0]?['icon'] ?? '01d';
    final feels = (current!['feels_like'] as num?)?.toDouble() ?? 0;
    final humidity = (current!['humidity'] as num?)?.toDouble() ?? 0;
    final wind = (current!['wind_speed'] as num?)?.toDouble() ?? 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)],
      ),
      child: Row(
        children: [
          Image.network(
            'https://openweathermap.org/img/wn/$icon@4x.png',
            width: 110,
            errorBuilder: (_, __, ___) => const Icon(Icons.error, size: 50),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Feels like ${feels.toStringAsFixed(0)}°', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _infoTile('Humidity', '${humidity.toStringAsFixed(0)}%'),
                    const SizedBox(width: 12),
                    _infoTile('Wind', '${wind.toStringAsFixed(0)} m/s'),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: humidity / 100.0,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: Colors.white70,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
