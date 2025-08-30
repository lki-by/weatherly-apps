import 'package:get/get.dart';

class AuthController extends GetxController {
  final name = ''.obs;
  final email = ''.obs;
  final password = ''.obs;
  final isLoggedIn = false.obs;
  var username = "".obs;

  bool register(String newName, String newEmail, String newPassword) {
    // Cek jika email sudah terdaftar
    if (email.value == newEmail && email.value.isNotEmpty) {
      return false;
    }
    name.value = newName;
    email.value = newEmail;
    password.value = newPassword;
    username.value = newName;
    return true;
  }

  bool login(String inputEmail, String inputPassword) {
    if (inputEmail == email.value &&
        inputPassword == password.value &&
        inputEmail.isNotEmpty) {
      isLoggedIn.value = true;
      return true;
    }
    return false;
  }

  void logout() {
    isLoggedIn.value = false;
  }
}
