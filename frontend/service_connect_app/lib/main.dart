import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

// 1. VARIABLE GLOBAL: El "notificador" que escuchará toda la app
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. ESCUCHADOR: Este widget reconstruye el MaterialApp cada vez que themeNotifier cambia
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'ServiceConnect',
          debugShowCheckedModeBanner: false,
          
          // MODO DE TEMA ACTUAL (Escuchando al notifier)
          themeMode: currentMode,

          // 3. CONFIGURACIÓN DEL MODO CLARO
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5), 
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFE8D500),
              surface: Colors.white,
              onSurface: Colors.black, // Letras negras en modo claro
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
              ),
              prefixIconColor: Colors.grey,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8D500),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // 4. CONFIGURACIÓN DEL MODO OSCURO
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B0B0B), // Fondo negro 
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFE8D500),
              surface: Color(0xFF141414),
              onSurface: Colors.white, // Letras blancas en modo oscuro
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1C1C1C),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixIconColor: const Color(0xFF888888),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8D500),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}