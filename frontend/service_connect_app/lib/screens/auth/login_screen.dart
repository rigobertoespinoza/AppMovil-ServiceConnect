import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../home/home_screen.dart';
import 'register_screen.dart';
import 'package:service_connect_app/screens/home/home_cliente_screen.dart';
import 'package:service_connect_app/screens/home/home_admin_screen.dart';
import 'package:service_connect_app/screens/auth/recuperar_password.dart'; 
import '../../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  final _storage = const FlutterSecureStorage();

  Future<void> _iniciarSesion() async {
    setState(() => _isLoading = true);

    final String urlBackend ='https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/login';

    try {
      final response = await http.post(
        Uri.parse(urlBackend),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _emailController.text.trim(),
          'password': _passwordController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        
        // Extraemos los datos del usuario
        final String nombreUsuario = data['usuario']['name'];
        final String rol = data['usuario']['role']; 

        // Guardamos todo en el almacenamiento seguro
        await _storage.write(key: 'jwt_token', value: token);
        await _storage.write(key: 'user_role', value: rol);
        await _storage.write(key: 'user_name', value: nombreUsuario);

        if (mounted) {
          _mostrarMensaje(
            "Bienvenido $nombreUsuario!",
            const Color(0xFF22C55E),
          );
          
          // REDIRECCIÓN POR ROL 
          if (rol == 'usuario' || rol == 'cliente') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => HomeClienteScreen(userName: nombreUsuario), 
              ),
            );
          } else if (rol == 'proveedor') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (rol == 'admin' || rol == 'super_admin' || rol == 'superadmin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => HomeAdminScreen(userName: nombreUsuario),
              ),
            );
          } else {
             Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        }
      } else if (response.statusCode == 401) {
        if (mounted) {
          _mostrarMensaje(
            "Correo o contraseña incorrectos",
            const Color(0xFFEF4444),
          );
        }
      } else {
        if (mounted) {
          _mostrarMensaje("Error del servidor", const Color(0xFFE8D500));
        }
      }
    } catch (e) {
      if (mounted) {
        _mostrarMensaje(
          "No se pudo conectar al servidor.",
          const Color(0xFFEF4444),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarMensaje(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Detectamos si el modo oscuro está activo actualmente
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              // BOTÓN PARA CAMBIAR TEMA 
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(
                    isDarkMode ? Icons.light_mode : Icons.dark_mode,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    // Cambiamos el valor global, y toda la app se repinta
                    themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                  },
                ),
              ),
              const SizedBox(height: 40),

              // LOGO 
              Center(child: Image.asset('assets/images/logo2.png', height: 135)),
              const SizedBox(height: 30),

              //Text(
                //"Iniciar Sesión",
                //textAlign: TextAlign.center,
                //style: TextStyle(
                  //fontSize: 33,
                  //fontWeight: FontWeight.bold,
                  // Color dinámico para el título
                  //color: Theme.of(context).colorScheme.onSurface, 
                //),
              //),

              //const SizedBox(height: 8),
              //const Text(
                //"Ingresa tus credenciales para continuar",
                //textAlign: TextAlign.center,
                //style: TextStyle(fontSize: 14, color: Color(0xFF888888)),
              //),
              //const SizedBox(height: 32),

              // CORREO CON EFECTO PUSH 
              TextField(
                controller: _emailController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Correo Electrónico',
                  hintStyle: const TextStyle(color: Color(0xFF888888)),
                  filled: true,
                  // Fondo oscuro si es de noche, blanco si es de día
                  fillColor: isDarkMode ? const Color(0xFF1C1C1C) : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode ? Colors.transparent : const Color(0xFFDDDDDD),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFE8D500),
                      width: 2,
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: Color(0xFF888888),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),

              // CONTRASEÑA CON EFECTO PUSH 
              TextField(
                controller: _passwordController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Contraseña',
                  hintStyle: const TextStyle(color: Color(0xFF888888)),
                  filled: true,
                  fillColor: isDarkMode ? const Color(0xFF1C1C1C) : Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode ? Colors.transparent : const Color(0xFFDDDDDD),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFE8D500),
                      width: 2,
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF888888),
                  ),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 10),

              // OLVIDÉ MI CONTRASEÑA
             Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RecuperarPasswordScreen()),
                      );
                    },
                    child: const Text(
                      "¿Olvidaste tu contraseña?",
                      style: TextStyle(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
                const SizedBox(height: 10,),

              // BOTÓN LOGIN
              _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color.fromARGB(255, 240, 221, 18),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _iniciarSesion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8D500), 
                        foregroundColor: Colors.black, 
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'INICIAR SESIÓN ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),

              const SizedBox(height: 24),

              // SEPARADOR
              Row(
                children: [
                  Expanded(
                    child: Divider(color: isDarkMode ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD), thickness: 1),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "O",
                      style: TextStyle(color: Color(0xFF888888)),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: isDarkMode ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD), thickness: 1),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // BOTÓN REGISTRARSE 
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(
                    color: isDarkMode ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'CREAR CUENTA NUEVA',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.w600,
                    // Texto dinámico
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}