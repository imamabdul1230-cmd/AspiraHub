import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/aduan_page.dart';
import '../views/login_page.dart';

class SavedAccount {
  final String username;
  final String password;
  final String role;

  const SavedAccount({
    required this.username,
    required this.password,
    required this.role,
  });
}

class AuthController extends GetxController {
  final Random _random = Random();

  final RxString username = ''.obs;
  final RxString role = 'Mahasiswa'.obs;
  final RxBool isLoggedIn = false.obs;
  final RxBool obscurePassword = true.obs;

  // Daftar akun yang pernah berhasil login di sesi ini
  final RxList<SavedAccount> savedAccounts = <SavedAccount>[].obs;

  // Captcha hitungan acak
  final RxInt angkaPertama = 1.obs;
  final RxInt angkaKedua = 6.obs;

  int get jawabanBenar => angkaPertama.value + angkaKedua.value;
  String get pertanyaanHitungan =>
      '${angkaPertama.value} + ${angkaKedua.value} = ?';

  bool get isPengelola => role.value == 'Pengelola';

  @override
  void onInit() {
    super.onInit();
    generateCaptcha();
  }

  void generateCaptcha() {
    angkaPertama.value = _random.nextInt(8) + 1;
    angkaKedua.value = _random.nextInt(8) + 1;
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void setRole(String selectedRole) {
    role.value = selectedRole;
  }

  void _showMessage(String message) {
    final ctx = Get.context;
    if (ctx == null) return;
    ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool login({
    required String inputUsername,
    required String inputPassword,
    required String inputJawaban,
    required String selectedRole,
  }) {
    final cleanUser = inputUsername.trim();
    final cleanPass = inputPassword;

    // 1. Cek apakah username ini sudah pernah tersimpan dengan password tertentu
    final existing = savedAccounts.firstWhereOrNull(
          (acc) => acc.username.toLowerCase() == cleanUser.toLowerCase(),
    );

    if (existing != null && existing.password != cleanPass) {
      generateCaptcha();
      _showMessage(
        'Password salah untuk akun "${existing.username}"! Tidak bisa masuk, soal hitungan diacak ulang.',
      );
      return false;
    }

    // 2. Cek jawaban kuis hitungan
    final parsed = int.tryParse(inputJawaban.trim());
    if (parsed == null || parsed != jawabanBenar) {
      generateCaptcha();
      _showMessage(
        'Jawaban hitungan salah! Tidak bisa masuk, silakan isi ulang.',
      );
      return false;
    }

    // 3. Simpan / perbarui kredensial akun yang berhasil login
    if (existing == null) {
      savedAccounts.insert(
        0,
        SavedAccount(
          username: cleanUser,
          password: cleanPass,
          role: selectedRole,
        ),
      );
    } else {
      final idx = savedAccounts.indexOf(existing);
      savedAccounts[idx] = SavedAccount(
        username: cleanUser,
        password: cleanPass,
        role: selectedRole,
      );
    }

    username.value = cleanUser;
    role.value = selectedRole;
    isLoggedIn.value = true;
    generateCaptcha();

    Get.offAll(() => AduanPage());

    Future.delayed(const Duration(milliseconds: 120), () {
      _showMessage('Login berhasil sebagai ${role.value} (${username.value})');
    });

    return true;
  }

  void logout() {
    username.value = '';
    role.value = 'Mahasiswa';
    isLoggedIn.value = false;
    generateCaptcha();
    Get.offAll(() => const LoginPage());
  }
}