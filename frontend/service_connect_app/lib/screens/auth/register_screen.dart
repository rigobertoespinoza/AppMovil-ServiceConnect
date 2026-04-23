import 'package:flutter/material.dart';
import 'provider_register_screen.dart';
import 'client_register_screen.dart';
import '../../main.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  void _seleccionarRol(BuildContext context, String rol) {
    if (rol == 'Proveedor') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProviderRegisterScreen()),
      );
    } else if (rol == 'Cliente') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ClientRegisterScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🕵️‍♂️ Detectamos el tema actual
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Quité el backgroundColor fijo para que use el del tema global (claro u oscuro)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // La flecha de retroceso cambia de color dinámicamente
        iconTheme: IconThemeData(color: isDarkMode ? const Color(0xFFE8D500) : Colors.black),
        actions: [
          // 🌓 BOTÓN PARA CAMBIAR TEMA 
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
            onPressed: () {
              themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8), // Un pequeño margen derecho
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // TÍTULO
              Text(
                "¿Qué estás buscando?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface, // Color dinámico (blanco o negro)
                ),
              ),
              const SizedBox(height: 10),
              
              // SUBTÍTULO
              const Text(
                "Selecciona el tipo de cuenta que deseas crear para continuar",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF888888), // El gris se ve bien en ambos temas
                ),
              ),
              const SizedBox(height: 40),

              // TARJETA DE CLIENTE
              _buildRoleCard(
                context: context,
                titulo: "Soy Cliente",
                descripcion: "Quiero buscar y contratar profesionales para mis proyectos o reparaciones.",
                icono: Icons.person_search_outlined,
                rol: 'Cliente',
                isDarkMode: isDarkMode,
              ),
              
              const SizedBox(height: 20),

              // TARJETA DE PROVEEDOR
              _buildRoleCard(
                context: context,
                titulo: "Soy Proveedor",
                descripcion: "Quiero ofrecer mis servicios y encontrar nuevos clientes en la plataforma.",
                icono: Icons.handyman_outlined,
                rol: 'Proveedor',
                isDarkMode: isDarkMode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET EXTRAÍDO PARA NO REPETIR CÓDIGO
  Widget _buildRoleCard({
    required BuildContext context,
    required String titulo,
    required String descripcion,
    required IconData icono,
    required String rol,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: () => _seleccionarRol(context, rol),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // Si es oscuro usamos el gris fuerte, si es claro usamos blanco
          color: isDarkMode ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          // En modo claro le ponemos un borde suave para que resalte
          border: Border.all(
            color: isDarkMode ? Colors.transparent : const Color(0xFFDDDDDD),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Círculo amarillo con el ícono
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8D500).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: const Color(0xFFE8D500), size: 32),
            ),
            const SizedBox(width: 20),
            
            // Textos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      // Texto dinámico
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    descripcion,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF888888),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            
            // Flecha indicadora
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFF555555),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}