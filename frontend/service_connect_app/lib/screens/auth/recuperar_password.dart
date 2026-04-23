import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RecuperarPasswordScreen extends StatefulWidget {
  const RecuperarPasswordScreen({super.key});

  @override
  State<RecuperarPasswordScreen> createState() => _RecuperarPasswordScreenState();
}

class _RecuperarPasswordScreenState extends State<RecuperarPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _nuevaPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _codigoEnviado = false; 

  // FASE 1: Solicitar código al correo
  Future<void> _enviarCorreo() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _mostrarMensaje("Ingresa un correo válido", Colors.redAccent);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/auth/recuperar-password?email=$email');
      
      final response = await http.post(url);

      if (response.statusCode == 200) {
        setState(() => _codigoEnviado = true);
        _mostrarMensaje("Código enviado. Revisa tu correo.", const Color.fromARGB(255, 16, 202, 25));
      } else {
        _mostrarMensaje("Error: El correo no está registrado.", const Color.fromARGB(255, 240, 41, 41));
      }
    } catch (e) {
      _mostrarMensaje("Error de conexión al servidor.", Colors.redAccent);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // FASE 2: Validar el código y cambiar la contraseña en la BD
  Future<void> _restablecerPassword() async {
    final email = _emailController.text.trim();
    final codigo = _codigoController.text.trim();
    final nuevaPassword = _nuevaPasswordController.text.trim();

    if (codigo.length != 6 || nuevaPassword.length < 6) {
      _mostrarMensaje("El código debe ser de 6 dígitos y la clave de 6+ caracteres", const Color.fromARGB(255, 231, 51, 51));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/auth/reset-password');
      
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "code": codigo,
          "new_password": nuevaPassword,
        }),
      );

      if (response.statusCode == 200) {
        _mostrarMensaje("¡Contraseña actualizada con éxito!", const Color.fromARGB(255, 38, 223, 44));
        
        // Esperamos 2 segundos y lo regresamos al Login
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context); 
      } else {
        final errorData = jsonDecode(response.body);
        _mostrarMensaje(errorData['detail'] ?? "Código incorrecto", Colors.redAccent);
      }
    } catch (e) {
      _mostrarMensaje("Error de conexión", Colors.redAccent);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _mostrarMensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: isDarkMode ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: const Color(0xFFFFD700).withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(
                    _codigoEnviado ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded,
                    size: 80,
                    color: const Color(0xFFFFD700),
                  ),
                ),
                const SizedBox(height: 30),
                
                Text(
                  _codigoEnviado ? "Ingresa tu Código" : "Recuperar Contraseña",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(height: 15),
                Text(
                  _codigoEnviado 
                      ? "Hemos enviado un código de 6 dígitos a ${_emailController.text}"
                      : "Ingresa tu correo electrónico y te enviaremos un código de verificación.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 40),

                if (!_codigoEnviado) ...[
                  _buildTextField(context, _emailController, "Correo Electrónico", Icons.email_outlined, false),
                  const SizedBox(height: 30),
                  _buildBoton("Enviar Código", _enviarCorreo),
                ] else ...[
                  _buildTextField(context, _codigoController, "Código de 6 dígitos", Icons.numbers, false, isNumber: true),
                  const SizedBox(height: 15),
                  _buildTextField(context, _nuevaPasswordController, "Nueva Contraseña", Icons.lock_outline, true),
                  const SizedBox(height: 30),
                  _buildBoton("Guardar Nueva Contraseña", _restablecerPassword),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(BuildContext context, TextEditingController controller, String label, IconData icon, bool isPassword, {bool isNumber = false}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.emailAddress,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2)),
      ),
    );
  }

  Widget _buildBoton(String texto, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
            : Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}