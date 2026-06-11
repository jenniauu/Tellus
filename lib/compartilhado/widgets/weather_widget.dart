import 'package:flutter/material.dart';

class WeatherWidget extends StatefulWidget {
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  String selectedCity = "São Paulo";
  final List<String> cities = ["São Paulo", "Rio de Janeiro", "Belo Horizonte", "Brasília", "Curitiba", "Recife"];

  final Map<String, Map<String, dynamic>> mockWeather = {
    "São Paulo": {"temp": 23, "condition": "Parcialmente nublado", "icon": "☁️", "max": 27, "min": 17, "humidity": 65},
    "Rio de Janeiro": {"temp": 28, "condition": "Ensolarado", "icon": "☀️", "max": 31, "min": 22, "humidity": 55},
    "Belo Horizonte": {"temp": 21, "condition": "Chuva leve", "icon": "🌧️", "max": 24, "min": 16, "humidity": 80},
    "Brasília": {"temp": 26, "condition": "Céu limpo", "icon": "☀️", "max": 29, "min": 18, "humidity": 45},
    "Curitiba": {"temp": 18, "condition": "Nublado", "icon": "☁️", "max": 21, "min": 14, "humidity": 75},
    "Recife": {"temp": 29, "condition": "Ensolarado", "icon": "☀️", "max": 32, "min": 25, "humidity": 70},
  };

  @override
  Widget build(BuildContext context) {
    final weather = mockWeather[selectedCity]!;

    return GestureDetector(
      onTap: _showCitySelector,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.lightBlue.shade50,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.blue.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Text(weather['icon'], style: const TextStyle(fontSize: 52)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedCity, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(weather['condition'], style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 4),
                  Text('${weather['temp']}°C', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  Text('Máx: ${weather['max']}°  Min: ${weather['min']}°', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            Column(
              children: [
                const Icon(Icons.location_on, color: Color(0xFF5B8F54)),
                Text('${weather['humidity']}%', style: const TextStyle(fontSize: 14)),
                const Text('UMID', style: TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCitySelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: 320,
        child: Column(
          children: [
            const Text('Escolher Cidade', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  return ListTile(
                    title: Text(city),
                    trailing: selectedCity == city ? const Icon(Icons.check, color: Color(0xFF5B8F54)) : null,
                    onTap: () {
                      setState(() => selectedCity = city);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}