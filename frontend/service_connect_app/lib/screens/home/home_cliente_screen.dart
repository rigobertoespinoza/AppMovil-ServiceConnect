import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:service_connect_app/screens/auth/login_screen.dart'; // Verifica que esta ruta sea correcta
import '../../main.dart'; 

class HomeClienteScreen extends StatefulWidget {
  final String userName;

  const HomeClienteScreen({super.key, required this.userName});

  @override
  State<HomeClienteScreen> createState() => _HomeClienteScreenState();
}

class _HomeClienteScreenState extends State<HomeClienteScreen> {
  int _selectedIndex = 0;
  String _categoriaSeleccionada = 'Mecánico';

  final List<Map<String, dynamic>> _categorias = [
    {'nombre': 'Mecánico', 'icono': Icons.build},
    {'nombre': 'Plomero', 'icono': Icons.plumbing},
    {'nombre': 'Electricista', 'icono': Icons.electrical_services},
    {'nombre': 'Albañil', 'icono': Icons.architecture},
    {'nombre': 'Vulkanizadora', 'icono': Icons.tire_repair}, 
  ];

  // FUNCIÓN PARA CERRAR SESIÓN
  Future<void> _cerrarSesion() async {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'jwt_token');

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildSearchBar(context),
              const SizedBox(height: 20),
              _buildCategorias(context),
              const SizedBox(height: 20),
              _buildRecomendacionesHeader(context),
              const SizedBox(height: 15),
              Expanded(child: _buildListaProveedores(context)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  // 1. HEADER (Botón de Tema, Notificaciones y Salir)
  Widget _buildHeader(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, color: Color(0xFFFFD700), size: 30),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Bienvenido de vuelta",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  "${widget.userName} 👋",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[900] : Colors.white,
                shape: BoxShape.circle,
                border: isDarkMode ? null : Border.all(color: const Color(0xFFDDDDDD)),
              ),
              child: IconButton(
                icon: Icon(
                  isDarkMode ? Icons.light_mode : Icons.dark_mode, 
                  color: isDarkMode ? Colors.white : Colors.black
                ),
                onPressed: () {
                  themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[900] : Colors.white,
                shape: BoxShape.circle,
                border: isDarkMode ? null : Border.all(color: const Color(0xFFDDDDDD)),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications, color: Color(0xFFFFD700)),
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
                onPressed: _cerrarSesion,
                tooltip: 'Cerrar sesión',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 2. BUSCADOR INTELIGENTE
  Widget _buildSearchBar(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: isDarkMode ? null : Border.all(color: const Color(0xFFDDDDDD)),
      ),
      child: TextField(
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: const InputDecoration(
          hintText: 'Buscar mecánico, plomero...',
          hintStyle: TextStyle(color: Colors.grey),
          prefixIcon: Icon(Icons.search, color: Colors.blue),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  // 3. CATEGORÍAS
  Widget _buildCategorias(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categorias.length,
        itemBuilder: (context, index) {
          bool isSelected = _categoriaSeleccionada == _categorias[index]['nombre'];
          return GestureDetector(
            onTap: () => setState(() => _categoriaSeleccionada = _categorias[index]['nombre']),
            child: Padding(
              padding: const EdgeInsets.only(right: 20.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[900] : Colors.white,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: const Color(0xFFFFD700), width: 2)
                          : Border.all(color: isDarkMode ? Colors.transparent : const Color(0xFFDDDDDD)),
                    ),
                    child: Icon(
                      _categorias[index]['icono'],
                      color: isSelected ? const Color(0xFFFFD700) : Colors.grey,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _categorias[index]['nombre'],
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFFFD700) : Colors.grey,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 4. HEADER RECOMENDACIONES
  Widget _buildRecomendacionesHeader(BuildContext context) {
    return Row(
      children: [
        Text(
          "Proveedores Recomendados ",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          "IA",
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 5. LISTA DE PROVEEDORES (IA)
  Widget _buildListaProveedores(BuildContext context) {
    final String urlBackend = 'https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/providers/recommendations?service=$_categoriaSeleccionada';

    return FutureBuilder<http.Response>(
      future: http.get(
        Uri.parse(urlBackend),
        headers: {"ngrok-skip-browser-warning": "true", "Accept": "application/json"},
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)));
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error de conexión: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
        }

        if (snapshot.hasData && snapshot.data!.statusCode == 200) {
          try {
            final data = jsonDecode(snapshot.data!.body);
            final List proveedores = data['proveedores'] ?? [];

            if (proveedores.isEmpty) {
              return const Center(child: Text("Aún no hay proveedores registrados", style: TextStyle(color: Colors.grey)));
            }

            return ListView.builder(
              itemCount: proveedores.length,
              itemBuilder: (context, index) {
                final prov = proveedores[index];
                IconData iconoServicio = Icons.build;
                String servicioStr = (prov['service']?.toString() ?? 'Servicio').toLowerCase();
                if (servicioStr.contains('plom')) iconoServicio = Icons.plumbing;
                if (servicioStr.contains('elec')) iconoServicio = Icons.electrical_services;
                if (servicioStr.contains('alba')) iconoServicio = Icons.architecture;
                if (servicioStr.contains('vulka') || servicioStr.contains('llanta')) iconoServicio = Icons.tire_repair;

                String nombre = prov['name']?.toString() ?? 'Sin nombre';
                String servicio = prov['service']?.toString() ?? 'Servicio Profesional';
                String ciudad = prov['address']?.toString() ?? 'Ubicación pendiente';
                String rating = prov['rating']?.toString() ?? '5.0';
                String scoreIA = prov['ai_score']?.toString() ?? '80.0';
                String categoria = prov['categoria_ia']?.toString() ?? 'Regular'; // Extraer categoría

                return _proveedorCard(context, nombre, servicio, ciudad, rating, "Afinidad: $scoreIA%", categoria, iconoServicio);
              },
            );
          } catch (e) {
            return const Center(child: Text("Error al leer los datos de la IA", style: TextStyle(color: Colors.redAccent)));
          }
        }
        return const Center(child: Text("No se pudo cargar la información", style: TextStyle(color: Colors.grey)));
      },
    );
  }

  // TARJETA REUTILIZABLE CON DISEÑO INTELIGENTE
  Widget _proveedorCard(BuildContext context, String nombre, String servicio, String ciudad, String rating, String textoDestacado, String categoria, IconData icono) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDarkMode ? Colors.grey[800]! : const Color(0xFFDDDDDD)),
      ),
      child: Row(
        children: [
          // Icono del proveedor
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[850] : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icono, color: isDarkMode ? Colors.white : Colors.black, size: 30),
          ),
          const SizedBox(width: 15),
          // Info Central
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text("$servicio - $ciudad", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFD700), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      rating,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                // USAMOS TU FUNCIÓN DE BADGE AQUÍ
                _buildBadgeCategoria(categoria),
              ],
            ),
          ),
          // Affinidad y Botón
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                textoDestacado,
                style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: Color(0xFFFFD700)),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                ),
                onPressed: () {},
                child: const Text("Ver perfil", style: TextStyle(color: Color(0xFFFFD700), fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // FUNCIÓN DEL BADGE (Bueno, Regular, Malo)
  Widget _buildBadgeCategoria(String categoria) {
    Color colorBusca;
    IconData icono;

    switch (categoria) {
      case 'Bueno':
        colorBusca = Colors.green;
        icono = Icons.check_circle;
        break;
      case 'Regular':
        colorBusca = Colors.orange;
        icono = Icons.info_outline;
        break;
      case 'Malo':
        colorBusca = Colors.red;
        icono = Icons.warning_amber_rounded;
        break;
      default:
        colorBusca = Colors.grey;
        icono = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorBusca.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorBusca),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: colorBusca),
          const SizedBox(width: 4),
          Text(
            categoria,
            style: TextStyle(
              color: colorBusca,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // 6. BOTTOM NAVIGATION BAR DINÁMICO
  Widget _buildBottomNav(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BottomNavigationBar(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFFFD700),
      unselectedItemColor: isDarkMode ? Colors.grey : const Color(0xFF888888),
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Servicios'),
        BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mapa'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}