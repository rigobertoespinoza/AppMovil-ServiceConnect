import 'package:flutter/material.dart';

class HomeAdminScreen extends StatelessWidget {
  final String userName;

  const HomeAdminScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8D500),
        title: const Text(
          "Panel de Control - Admin", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.admin_panel_settings, size: 100, color: Color(0xFFE8D500)),
            const SizedBox(height: 20),
            Text(
              "¡Hola, Jefe $userName!",
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Aquí irán las métricas y control de usuarios.",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}