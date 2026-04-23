import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'auth/login_screen.dart';
import 'home/home_cliente_screen.dart';
import 'home/home_admin_screen.dart';
import 'home/home_screen.dart'; // Pantalla temporal del proveedor

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _iniciarApp();
  }

  Future<void> _iniciarApp() async {
    // Le damos unos segundos para que se vea el logo
    await Future.delayed(const Duration(seconds: 3));

    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');
    String? rol = await storage.read(key: 'user_role'); // Leemos el rol
    String? nombre = await storage.read(key: 'user_name'); // Leemos el nombre

    if (!mounted) return;

    if (token != null && rol != null) {
      // ENRUTADOR INTELIGENTE SEGÚN EL ROL
      Widget destinationScreen;

      switch (rol.toLowerCase()) {
        case 'admin':
        case 'super_admin':
        case 'superadmin':
          destinationScreen = HomeAdminScreen(userName: nombre ?? "Admin");
          break;
        case 'proveedor':
          destinationScreen = const HomeScreen(); // Cambiare esto cuando tenga la de proveedor
          break;
        case 'cliente':
        case 'usuario':
          destinationScreen = HomeClienteScreen(userName: nombre ?? "Usuario");
          break;
        default:
          destinationScreen = const LoginScreen();
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => destinationScreen),
      );
    } else {
      // Si no hay token o no hay rol, al Login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // No ponemos 'backgroundColor' en el Scaffold.
    // De esta manera, Flutter tomará automáticamente el color de fondo 
    // que configuramos en el archivo main.dart (Gris clarito u Oscuro).
    
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo2.png',
              width: 330, // tamaño logo
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 5),
            Text(
              "Encuentra tu servicio ideal",
              style: TextStyle(
                fontSize: 16, 
                // Usamos el color de la letra del tema actual, pero un poco transparente para que se vea sutil
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Color(0xFFE8D500)),
          ],
        ),
      ),
    );
  }
}