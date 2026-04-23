import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../main.dart'; // 👈 Importamos main para el botón del tema

class ClientRegisterScreen extends StatefulWidget {
  const ClientRegisterScreen({super.key});

  @override
  State<ClientRegisterScreen> createState() => _ClientRegisterScreenState();
}

class _ClientRegisterScreenState extends State<ClientRegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;

  Future<void> _registrarCliente() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, llena todos los campos", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: Color(0xFFE8D500),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String urlBackend = 'https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/register'; 

    try {
      final response = await http.post(
        Uri.parse(urlBackend),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'password': _passwordController.text.trim(),
          'role': 'cliente', 
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("¡Cuenta creada exitosamente!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: Color(0xFF22C55E),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error del servidor: ${response.body}", style: const TextStyle(color: Colors.white)),
              backgroundColor: const Color(0xFFEF4444),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error de conexión con el servidor. Revisa Ngrok.", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 🧹 CÓDIGO LIMPIO: Ahora hereda el diseño del main.dart
  Widget _buildTextField({required TextEditingController controller, required String hintText, required IconData icon, bool isPassword = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface), // Texto dinámico
      obscureText: isPassword,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon), // El color del ícono lo decide main.dart
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // backgroundColor eliminado para que sea dinámico
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDarkMode ? const Color(0xFFE8D500) : Colors.black),
        title: Text("Registro de Cliente", style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: () {
              themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Crea tu cuenta",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              const Text(
                "Regístrate para buscar y contratar a los mejores profesionales en tu área.",
                style: TextStyle(fontSize: 14, color: Color(0xFF888888), height: 1.4),
              ),
              const SizedBox(height: 32),

              _buildTextField(controller: _nameController, hintText: 'Nombre Completo', icon: Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(controller: _emailController, hintText: 'Correo Electrónico', icon: Icons.email_outlined, type: TextInputType.emailAddress),
              const SizedBox(height: 16),
              _buildTextField(controller: _phoneController, hintText: 'Teléfono', icon: Icons.phone_android_outlined, type: TextInputType.phone),
              const SizedBox(height: 16),
              _buildTextField(controller: _passwordController, hintText: 'Contraseña', icon: Icons.lock_outline, isPassword: true),
              const SizedBox(height: 40),

              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFE8D500)))
                  : ElevatedButton(
                      onPressed: _registrarCliente,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8D500),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('CREAR CUENTA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}