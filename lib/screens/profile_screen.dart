import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String username;
  const ProfileScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    String selectedLanguage = 'English';
    final box = GetStorage();
    bool isDark = box.read('isDark') ?? false;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(160),
        child: Container(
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
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  right: 20,
                  top: 10,
                  child: IconButton(
                    onPressed: () {
                      Get.offAll(() => LoginScreen());
                    },
                    icon: const FaIcon(FontAwesomeIcons.arrowRightFromBracket,
                        color: Colors.white),
                    tooltip: "Logout",
                  ),
                ),
                // Tambahkan nama pengguna di bagian atas
                Positioned(
                  left: 20,
                  top: 18,
                  child: Text(
                    username,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                // Tambahkan tombol theme switcher di kanan atas
                Positioned(
                  right: 60,
                  top: 10,
                  child: IconButton(
                    onPressed: () {
                      isDark = !isDark;
                      box.write('isDark', isDark);
                      Get.changeThemeMode(
                          isDark ? ThemeMode.dark : ThemeMode.light);
                    },
                    icon: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: Colors.white,
                    ),
                    tooltip:
                        isDark ? "Switch to Light Mode" : "Switch to Dark Mode",
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: Colors.deepPurple,
                          child: const FaIcon(FontAwesomeIcons.userAstronaut,
                              size: 54, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Nama pengguna sudah ditampilkan di atas, bisa dihapus di sini jika ingin
                      // Text(
                      //   username,
                      //   style: const TextStyle(
                      //     fontSize: 22,
                      //     fontWeight: FontWeight.bold,
                      //     color: Colors.white,
                      //     letterSpacing: 1.2,
                      //   ),
                      // ),
                      const SizedBox(height: 6),
                      // Edit Profile Button
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.snackbar("Coming Soon",
                              "Edit profile feature is coming soon!");
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text("Edit Profile"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.15),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: IntrinsicHeight(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // About Me Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: Colors.deepPurple.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.info_outline, color: Colors.deepPurple),
                            SizedBox(width: 8),
                            Text(
                              "About Me",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "A passionate user who loves exploring weather updates 🌦️",
                          style: TextStyle(
                              fontSize: 15, color: Colors.black54, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Weather Stats Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 6,
                  shadowColor: Colors.deepPurple.withOpacity(0.12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: const [
                            Icon(Icons.location_on,
                                color: Colors.deepPurple, size: 28),
                            SizedBox(height: 6),
                            Text("Favorite City",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 2),
                            Text("London",
                                style: TextStyle(color: Colors.black54)),
                          ],
                        ),
                        Container(
                          width: 1,
                          height: 48,
                          color: Colors.grey[300],
                        ),
                        Column(
                          children: const [
                            Icon(Icons.cloud,
                                color: Colors.deepPurple, size: 28),
                            SizedBox(height: 6),
                            Text("Last Checked",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 2),
                            Text("Rainy, 22°C",
                                style: TextStyle(color: Colors.black54)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Language Selection Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 4,
                  shadowColor: Colors.deepPurple.withOpacity(0.10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 18, horizontal: 22),
                    child: Row(
                      children: [
                        const Icon(Icons.language, color: Colors.deepPurple),
                        const SizedBox(width: 10),
                        const Text(
                          "Language",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Spacer(),
                        DropdownButton<String>(
                          value: selectedLanguage,
                          underline: Container(),
                          icon: const Icon(Icons.arrow_drop_down),
                          items: <String>[
                            'English',
                            'Bahasa',
                            'Español',
                            'Français',
                            'Deutsch'
                          ].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            Get.snackbar("Coming Soon",
                                "Language change is coming soon!");
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Back to Home button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.off(() => HomeScreen(username: username));
                    },
                    icon: const Icon(Icons.home),
                    label: const Text("Back to Home"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: const Color(0xFF6A4DFF),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                      elevation: 4,
                      shadowColor: Colors.deepPurpleAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Logout button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.offAll(() => LoginScreen());
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text("Logout"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      side:
                          const BorderSide(color: Color(0xFF6A4DFF), width: 2),
                      foregroundColor: const Color(0xFF6A4DFF),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
