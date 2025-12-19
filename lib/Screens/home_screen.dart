import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'search_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  String cityName = 'Cairo';
  double temp = 0;
  double tempMin = 0;
  double tempMax = 0;
  String weatherMain = '';
  bool isLoading = true;
  List forecastDays = [];
  List hourlyForecast = [];
  final String apiKey = '553c28bbf4c8e64908cd26bf6ad1401a';
  @override
  void initState() {
    super.initState();
    fetchWeather(cityName);
  }
  Future<void> fetchWeather(String city) async {
    setState(() => isLoading = true);
    try {
      final currentUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric',
      );
      final forecastUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric',
      );
      final currentRes = await http.get(currentUrl);
      final forecastRes = await http.get(forecastUrl);
      if (currentRes.statusCode == 200 &&
          forecastRes.statusCode == 200) {
        final currentData = jsonDecode(currentRes.body);
        final forecastData = jsonDecode(forecastRes.body);
        final dailyData = forecastData['list']
            .where((item) =>
                item['dt_txt'].toString().contains('12:00:00'))
            .toList();
        setState(() {
          cityName = currentData['name'];
          temp = (currentData['main']['temp'] as num).toDouble();
          tempMin =
              (currentData['main']['temp_min'] as num).toDouble();
          tempMax =
              (currentData['main']['temp_max'] as num).toDouble();
          weatherMain = currentData['weather'][0]['main'];
          forecastDays = dailyData.take(5).toList();
          hourlyForecast = forecastData['list'].take(8).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          cityName = 'City not found';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        cityName = 'Error';
      });
    }
  }
  IconData getWeatherIcon(String weather) {
    switch (weather) {
      case 'Clear':
        return Icons.wb_sunny;
      case 'Clouds':
        return Icons.cloud;
      case 'Rain':
        return Icons.grain;
      case 'Thunderstorm':
        return Icons.flash_on;
      case 'Snow':
        return Icons.ac_unit;
      default:
        return Icons.wb_cloudy;
    }
  }
  String getDayName(String date) {
    final day = DateTime.parse(date).weekday;
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[day - 1];
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.search,
              color: Color.fromARGB(255, 208, 206, 206)),
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
            if (result != null && result.toString().isNotEmpty) {
              fetchWeather(result.toString());
            }
          },
        ),
      ),
      body: Stack(
        children: [
          // الخلفية
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0F2027),
                  Color(0xFF203A43),
                  Color(0xFF2C5364),
                ],
              ),
            ),
          ),
          SafeArea(
            child: isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: Colors.white),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // ===== Current Weather =====
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            children: [
                              Text(
                                cityName,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 208, 206, 206),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${temp.round()}°',
                                style: const TextStyle(
                                  fontSize: 60,
                                  color:const Color.fromARGB(255, 208, 206, 206),
                                ),
                              ),
                              Text(
                                'H: ${tempMax.round()}°   L: ${tempMin.round()}°',
                                style: const TextStyle(
                                  color: const Color.fromARGB(255, 208, 206, 206),
                                ),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    getWeatherIcon(weatherMain),
                                    color: Colors.amber,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    weatherMain,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: const Color.fromARGB(255, 208, 206, 206),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 208, 206, 206).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hourly Forecast',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 208, 206, 206),
                                ),
                              ),
                              const SizedBox(height: 15),
                              SizedBox(
                                height: 110,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: hourlyForecast.length,
                                  itemBuilder: (context, index) {
                                    final hour =
                                        hourlyForecast[index];
                                    final time = DateTime.parse(
                                            hour['dt_txt'])
                                        .hour;
                                    return Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '$time:00',
                                            style: const TextStyle(
                                                color: const Color.fromARGB(255, 208, 206, 206)),
                                          ),
                                          const SizedBox(height: 6),
                                          Icon(
                                            getWeatherIcon(
                                                hour['weather'][0]
                                                    ['main']),
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${(hour['main']['temp'] as num).round()}°',
                                            style: const TextStyle(
                                                color:const Color.fromARGB(255, 208, 206, 206)),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 208, 206, 206).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '5-Day Forecast',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 208, 206, 206),
                                ),
                              ),
                              const SizedBox(height: 15),
                              ...forecastDays.map((day) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          vertical: 8),
                                  child: Row(
                                    children: [
                                      Text(
                                        getDayName(day['dt_txt']),
                                        style: const TextStyle(
                                            color: const Color.fromARGB(255, 208, 206, 206)),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        getWeatherIcon(
                                            day['weather'][0]
                                                ['main']),
                                        color: Colors.amber,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${(day['main']['temp_max'] as num).round()}° / ${(day['main']['temp_min'] as num).round()}°',
                                        style: const TextStyle(
                                            color: const Color.fromARGB(255, 208, 206, 206)),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
