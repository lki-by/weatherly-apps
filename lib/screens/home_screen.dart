import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'detail_weather_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HomeScreen extends StatefulWidget {
  final String? username;

  const HomeScreen({super.key, this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController searchC = TextEditingController();

  Map<String, dynamic>? yourCity;
  List<Map<String, dynamic>> nearestLocations = [];
  Map<String, dynamic>? searchResult; // <-- hasil pencarian kota
  List<Map<String, dynamic>> popularCities = [];
  DateTime? lastUpdated;
  bool _loading = false;

  final String apiKey = "70e46e114eb35bfe0f585883fb90f533";

  @override
  void initState() {
    super.initState();
    _showWelcome();
    _loadWeather();
    _loadPopularCities();
  }

  void _showWelcome() {
    if (widget.username != null && widget.username!.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.snackbar(
          "Welcome",
          "Halo ${widget.username}, selamat datang kembali!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.blueAccent,
          colorText: Colors.white,
        );
      });
    }
  }

  Future<void> _loadWeather() async {
    setState(() {
      _loading = true;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          "Location Disabled",
          "Please enable location service on your device.",
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        setState(() {
          _loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        Get.snackbar(
          "Location Permission",
          "Location permission is required to show your current city.",
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        setState(() {
          _loading = false;
        });
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      var userCityUrl =
          "https://api.openweathermap.org/data/2.5/weather?lat=${pos.latitude}&lon=${pos.longitude}&appid=$apiKey&units=metric";
      var res = await http.get(Uri.parse(userCityUrl));
      var data = json.decode(res.body);

      setState(() {
        yourCity = {
          "city": data['name'],
          "temp": (data['main']['temp'] as num).toDouble(),
          "condition": data['weather'][0]['main'],
          "icon": data['weather'][0]['icon'],
          "details": data,
          "latitude": pos.latitude,
          "longitude": pos.longitude,
        };
      });

      List<String> cities = ["Bandung", "Lampung", "Surabaya"];
      List<Map<String, dynamic>> tempNearest = [];

      for (var city in cities) {
        var url =
            "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
        var resp = await http.get(Uri.parse(url));
        var d = json.decode(resp.body);

        tempNearest.add({
          "city": d['name'],
          "temp": (d['main']['temp'] as num).toDouble(),
          "condition": d['weather'][0]['main'],
          "icon": d['weather'][0]['icon'],
          "details": d,
        });
      }

      setState(() {
        nearestLocations = tempNearest;
        lastUpdated = DateTime.now();
      });
    } catch (e) {
      debugPrint("Error load weather: $e");
      Get.snackbar(
        "Error",
        "Failed to get your location or weather data.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
    setState(() {
      _loading = false;
    });
  }

  Future<void> _loadPopularCities() async {
    List<String> cities = [
      "Jakarta",
      "Bandung",
      "Surabaya",
      "Medan",
      "Yogyakarta",
      "Denpasar"
    ];
    List<Map<String, dynamic>> tempPopular = [];
    for (var city in cities) {
      try {
        var url =
            "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
        var resp = await http.get(Uri.parse(url));
        var d = json.decode(resp.body);
        tempPopular.add({
          "city": d['name'],
          "temp": (d['main']['temp'] as num).toDouble(),
          "condition": d['weather'][0]['main'],
          "icon": d['weather'][0]['icon'],
          "details": d,
        });
      } catch (_) {}
    }
    setState(() {
      popularCities = tempPopular;
    });
  }

  Future<void> _searchCityWeather(String cityName) async {
    if (cityName.isEmpty) return;
    try {
      var url =
          "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric";
      var res = await http.get(Uri.parse(url));
      var data = json.decode(res.body);

      if (data['cod'] == 200) {
        setState(() {
          searchResult = {
            "city": data['name'],
            "temp": (data['main']['temp'] as num).toDouble(),
            "condition": data['weather'][0]['main'],
            "icon": data['weather'][0]['icon'],
            "details": data,
          };
        });
      } else {
        Get.snackbar("Not Found", "Kota tidak ditemukan!");
      }
    } catch (e) {
      debugPrint("Error search: $e");
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 2) {
      Get.toNamed('/profile');
    } else if (index == 1) {
      _showWeatherRadar(context);
    }
  }

  void _showWeatherRadar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF6A4DFF),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Weather Radar",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                // Radar animation (dummy)
                SizedBox(
                  height: 120,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (int i = 1; i <= 3; i++)
                          AnimatedContainer(
                            duration: Duration(milliseconds: 600 * i),
                            width: 60.0 * i,
                            height: 60.0 * i,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.08 * (4 - i)),
                            ),
                          ),
                        const Icon(Icons.radar, color: Colors.white, size: 48),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Stay alert! Always check the weather before going out.\n\n🌦️ Tips: Bring an umbrella if the forecast shows rain.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6A4DFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 24),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.explore),
                  label: const Text(
                    "Explore More Weather",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    // Bisa diarahkan ke fitur lain jika ingin
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper for country flag (dummy for Indonesia)
  String getFlag(String city) {
    final indoCities = [
      "Jakarta",
      "Bandung",
      "Surabaya",
      "Medan",
      "Yogyakarta",
      "Denpasar",
      "Lampung"
    ];
    if (indoCities.contains(city)) return "🇮🇩";
    return "🌎";
  }

  void _showGlobalNews(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF6A4DFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                FaIcon(FontAwesomeIcons.globe, color: Colors.white, size: 28),
                SizedBox(width: 10),
                Text(
                  "Global Weather News",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              "🌍 Stay updated with international weather events!\n\n- Heatwave in Europe\n- Heavy rain in Asia\n- Snowstorm in North America\n\nCheck your local news for more info.",
              style:
                  TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF6A4DFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                elevation: 2,
              ),
              icon: const FaIcon(FontAwesomeIcons.newspaper),
              label: const Text(
                "More News",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  String getWeatherIcon(String iconCode) {
    switch (iconCode) {
      case "01d":
        return "☀️";
      case "01n":
        return "🌙";
      case "02d":
      case "02n":
        return "⛅";
      case "03d":
      case "03n":
      case "04d":
      case "04n":
        return "☁️";
      case "09d":
      case "09n":
      case "10d":
      case "10n":
        return "🌧️";
      case "11d":
      case "11n":
        return "⛈️";
      case "13d":
      case "13n":
        return "❄️";
      default:
        return "🌡️";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF6F7FB),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6A4DFF),
        foregroundColor: Colors.white,
        icon: const FaIcon(FontAwesomeIcons.globeAmericas),
        label: const Text("Global News"),
        onPressed: () => _showGlobalNews(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient Header with refresh
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6A4DFF), Color(0xFF8F5CFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Explore\nWeatherly",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.1,
                        height: 1.2,
                      ),
                    ),
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 26,
                          child: CircleAvatar(
                            backgroundImage:
                                AssetImage("lib/assets/images/01n.png"),
                            radius: 22,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh, color: Colors.white),
                          onPressed: _loading
                              ? null
                              : () {
                                  _loadWeather();
                                  _loadPopularCities();
                                },
                          tooltip: "Refresh",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              /// Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.07),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: searchC,
                          onSubmitted: (value) => _searchCityWeather(value),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "Search Location...",
                            hintStyle: TextStyle(color: Colors.black38),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A4DFF), Color(0xFF8F5CFF)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () => _searchCityWeather(searchC.text),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              /// Your City
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Your City",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              if (lastUpdated != null)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                  child: Text(
                    "Last updated: ${DateFormat('HH:mm:ss').format(lastUpdated!)}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: yourCity == null
                    ? const Center(child: CircularProgressIndicator())
                    : _weatherCard(yourCity!, isPrimary: true),
              ),

              const SizedBox(height: 20),

              /// Hasil pencarian
              if (searchResult != null) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Search Result",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _weatherCard(searchResult!),
                ),
                const SizedBox(height: 20),
              ],

              /// Nearest Location
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Nearest Location",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: nearestLocations.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: nearestLocations
                            .map((loc) => _weatherCard(loc))
                            .toList(),
                      ),
              ),

              const SizedBox(height: 24),

              /// Popular Cities
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Popular Cities",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: popularCities.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: popularCities.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          final city = popularCities[idx];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => DetailWeatherScreen(data: city));
                            },
                            child: Container(
                              width: 120,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.deepPurple.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        getFlag(city['city']),
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        city['city'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${city['temp']}°C",
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    city['condition'],
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),

      /// Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF6A4DFF),
          unselectedItemColor: Colors.grey,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: [
            BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.houseChimney),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.satelliteDish),
              label: "",
            ),
            BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.userAstronaut),
              label: "",
            ),
          ],
        ),
      ),
    );
  }

  Widget _weatherCard(Map<String, dynamic> data, {bool isPrimary = false}) {
    return InkWell(
      onTap: () {
        if (data['details'] != null) {
          Get.to(() => DetailWeatherScreen(
                data: data,
              ));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [Color(0xFF6A4DFF), Color(0xFF8F5CFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: isPrimary
                  ? Colors.deepPurple.withOpacity(0.18)
                  : Colors.deepPurple.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['city'],
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: isPrimary ? Colors.white : Colors.black87,
                  ),
                ),
                // Tampilkan koordinat jika isPrimary (Your City)
                if (isPrimary &&
                    data['latitude'] != null &&
                    data['longitude'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 2),
                    child: Text(
                      "Lat: ${data['latitude'].toStringAsFixed(4)}, Lon: ${data['longitude'].toStringAsFixed(4)}",
                      style: TextStyle(
                        color: isPrimary ? Colors.white70 : Colors.black54,
                        fontSize: 13,
                      ),
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  "${data['temp']}°C",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isPrimary ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data['condition'],
                  style: TextStyle(
                    color: isPrimary ? Colors.white70 : Colors.black54,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: isPrimary
                    ? Colors.white.withOpacity(0.18)
                    : Colors.deepPurple.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(10),
              child: Text(
                getWeatherIcon(data['icon'] ?? ""),
                style: TextStyle(
                  fontSize: 48,
                  color: isPrimary ? Colors.white : Colors.deepPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
