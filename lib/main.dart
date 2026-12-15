import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/auth_controller.dart';
import 'views/login_page.dart';

void main() {
  Get.put(AuthController(), permanent: true);
  runApp(const PortalKampusApp());
}

class PortalKampusApp extends StatelessWidget {
  const PortalKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Portal Aduan Kampus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}