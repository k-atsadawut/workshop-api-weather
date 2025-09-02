import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController cityController = TextEditingController(
    text: "Bangkok",
  );
  Map<String, dynamic>? currentWeather;
  List<dynamic>? forecastList;

  // 🔑 ใส่ API Key ของคุณ
  final String apiKey = "5984789b98576b8f43720adf2aeb699a";

  Future<void> fetchWeather(String city) async {
    try {
      // Current Weather
      final currentUrl = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=th",
      );
      final currentResponse = await http.get(currentUrl);

      // Forecast 5 วัน
      final forecastUrl = Uri.parse(
        "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric&lang=th",
      );
      final forecastResponse = await http.get(forecastUrl);

      if (currentResponse.statusCode == 200 &&
          forecastResponse.statusCode == 200) {
        setState(() {
          currentWeather = json.decode(currentResponse.body);
          forecastList = json.decode(forecastResponse.body)['list'];
        });
      } else {
        setState(() {
          currentWeather = null;
          forecastList = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ ไม่สามารถดึงข้อมูลได้")),
        );
      }
    } catch (e) {
      setState(() {
        currentWeather = null;
        forecastList = null;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ เกิดข้อผิดพลาด: $e")));
    }
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case "clouds":
        return Icons.cloud;
      case "rain":
        return Icons.umbrella;
      case "clear":
        return Icons.wb_sunny;
      case "snow":
        return Icons.ac_unit;
      case "thunderstorm":
        return Icons.flash_on;
      default:
        return Icons.wb_cloudy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เช็คสภาพอากาศ + Forecast 5 วัน")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Input ชื่อเมือง
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: "ชื่อเมือง",
                hintText: "เช่น Bangkok, Tokyo, London",
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                fetchWeather(cityController.text.trim());
              },
              icon: const Icon(Icons.search),
              label: const Text("ค้นหาสภาพอากาศ"),
            ),
            const SizedBox(height: 20),

            // Current Weather
            if (currentWeather != null) ...[
              Text(
                "${currentWeather!['name']}, ${currentWeather!['sys']['country']}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Icon(
                _getWeatherIcon(currentWeather!['weather'][0]['main']),
                size: 80,
                color: Colors.orange,
              ),
              Text(
                "${currentWeather!['main']['temp']}°C",
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text("💧 ความชื้น: ${currentWeather!['main']['humidity']}%"),
              Text(
                "⛅ สภาพอากาศ: ${currentWeather!['weather'][0]['description']}",
              ),
            ],

            const SizedBox(height: 20),

            // Forecast 5 วัน
            if (forecastList != null) ...[
              const Text(
                "Forecast 5 วัน (ทุก 3 ชั่วโมง)",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: forecastList!.length,
                  itemBuilder: (context, index) {
                    final item = forecastList![index];
                    final dateTime = item['dt_txt'];
                    final temp = item['main']['temp'];
                    final condition = item['weather'][0]['main'];
                    final desc = item['weather'][0]['description'];
                    return ListTile(
                      leading: Icon(_getWeatherIcon(condition)),
                      title: Text("$dateTime: $temp°C"),
                      subtitle: Text(desc),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
