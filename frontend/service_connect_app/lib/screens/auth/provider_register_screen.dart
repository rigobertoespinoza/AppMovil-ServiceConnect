import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:io'; 
import 'package:image_picker/image_picker.dart'; 
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../main.dart';

class ProviderRegisterScreen extends StatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  State<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends State<ProviderRegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  
  String _selectedCategory = 'Selecciona tu oficio';
  bool _isLoading = false;
  bool _isFetchingLocation = false;

  File? _frontIdImage;
  File? _backIdImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _obtenerUbicacion() async {
    setState(() => _isFetchingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Enciende el GPS de tu teléfono.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Permisos de ubicación denegados.';
      }
      if (permission == LocationPermission.deniedForever) throw 'Permisos denegados permanentemente.';

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String direccionReal = "${place.street ?? ''}, ${place.locality ?? ''}";
        
        if (mounted) {
          setState(() {
            _locationController.text = direccionReal;
            _isFetchingLocation = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("📍 Ubicación obtenida", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFE8D500)));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ $e", style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFFEF4444)));
      }
    }
  }

  Future<void> _capturarFoto(bool isFront) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80, 
        maxWidth: 1200,
      );

      if (photo != null) {
        setState(() {
          if (isFront) {
            _frontIdImage = File(photo.path);
          } else {
            _backIdImage = File(photo.path);
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al abrir la cámara"), backgroundColor: Color(0xFFEF4444)),
      );
    }
  }

  Future<void> _enviarSolicitud() async {
    if (_frontIdImage == null || _backIdImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Faltan fotos de tu identificación", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFE8D500)),
      );
      return;
    }
    
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty || _selectedCategory == 'Selecciona tu oficio') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Llena todos los campos de texto", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFE8D500)),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String urlBackend = 'https://subgelatinoid-berniece-eurythmic.ngrok-free.dev/api/register/provider';

    try {
      var request = http.MultipartRequest('POST', Uri.parse(urlBackend));
      request.fields['name'] = _nameController.text.trim();
      request.fields['email'] = _emailController.text.trim();
      request.fields['phone'] = _phoneController.text.trim();
      request.fields['password'] = _passwordController.text.trim();
      request.fields['role'] = 'proveedor';
      request.fields['service'] = _selectedCategory;
      request.fields['address'] = _locationController.text.trim();

      request.files.add(await http.MultipartFile.fromPath('front_id', _frontIdImage!.path));
      request.files.add(await http.MultipartFile.fromPath('back_id', _backIdImage!.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Solicitud enviada con éxito.", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF22C55E)),
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: ${response.body}", style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFFEF4444)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🔌 Error de conexión con el servidor.", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFEF4444)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Hereda estilo del main.dart
  Widget _buildTextField({required TextEditingController controller, required String hintText, required IconData icon, bool isPassword = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      obscureText: isPassword,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon),
      ),
    );
  }

  // WIDGET DE FOTO: Dinámico para claro/oscuro
  Widget _buildImagePickerBox(String title, File? imageFile, VoidCallback onTap, bool isDarkMode) {
    bool isUploaded = imageFile != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUploaded ? const Color(0xFFE8D500) : (isDarkMode ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD)),
            width: 1.5,
          ),
        ),
        child: isUploaded
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(imageFile, fit: BoxFit.cover),
                    Container(color: Colors.black.withOpacity(0.5)),
                    const Center(child: Icon(Icons.check_circle, color: Color(0xFFE8D500), size: 40)),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt_outlined, color: Color(0xFF888888), size: 32),
                  const SizedBox(height: 8),
                  Text(title, style: const TextStyle(color: Color(0xFF888888))),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDarkMode ? const Color(0xFFE8D500) : Colors.black),
        title: Text("Registro de Proveedor", style: TextStyle(color: textColor, fontSize: 18)),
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
              Text("Datos Personales", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(controller: _nameController, hintText: 'Nombre Completo', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(controller: _emailController, hintText: 'Correo Electrónico', icon: Icons.email_outlined, type: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _buildTextField(controller: _phoneController, hintText: 'Teléfono', icon: Icons.phone_android_outlined, type: TextInputType.phone),
              const SizedBox(height: 12),
              _buildTextField(controller: _passwordController, hintText: 'Contraseña', icon: Icons.lock_outline, isPassword: true),
              const SizedBox(height: 24),

              Text("Área de Especialidad", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              // Dropdown adaptado
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF1C1C1C) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDarkMode ? Colors.transparent : const Color(0xFFDDDDDD)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: isDarkMode ? const Color(0xFF252525) : Colors.white,
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFE8D500)),
                    style: TextStyle(color: textColor, fontSize: 16),
                    items: ['Selecciona tu oficio', 
                            'Mecánico', 
                            'Plomero', 
                            'Electricista', 
                            'Albañil', 
                            'Vulkanizadora' 
                            ]
                        .map((String value) => DropdownMenuItem<String>(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (newValue) => setState(() => _selectedCategory = newValue!),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text("Ubicación de Trabajo", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(controller: _locationController, hintText: 'Ej. Av. Principal #123', icon: Icons.location_on_outlined),
              const SizedBox(height: 12),
              
              OutlinedButton.icon(
                onPressed: _isFetchingLocation ? null : _obtenerUbicacion,
                icon: _isFetchingLocation ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE8D500))) : const Icon(Icons.my_location, color: Color(0xFFE8D500)),
                label: Text(_isFetchingLocation ? 'Buscando ubicación...' : 'Obtener ubicación actual', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isDarkMode ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD), width: 1.5), 
                  padding: const EdgeInsets.symmetric(vertical: 14), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
              ),
              const SizedBox(height: 24),

              Text("Verificación de Identidad (INE/DNI)", style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text("Se requiere tomar foto en tiempo real por terminos de seguridad. No se permite subir desde galería.", style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildImagePickerBox("Frente", _frontIdImage, () => _capturarFoto(true), isDarkMode)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildImagePickerBox("Reverso", _backIdImage, () => _capturarFoto(false), isDarkMode)),
                ],
              ),
              const SizedBox(height: 40),

              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFE8D500)))
                  : ElevatedButton(
                      onPressed: _enviarSolicitud,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8D500),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('ENVIAR SOLICITUD A REVISIÓN', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                    ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}