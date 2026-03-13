import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../models/dueno.dart';
import '../services/firestore_service.dart'; // Importamos tu servicio que ya sabe subir fotos

class EditarPerfilPage extends StatefulWidget {
  final Dueno usuarioActual;

  const EditarPerfilPage({Key? key, required this.usuarioActual}) : super(key: key);

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final FirestoreService _firestoreService = FirestoreService();

  late TextEditingController _nombreController;
  late TextEditingController _emailController;
  late TextEditingController _telefonoController;
  late TextEditingController _domicilioController;

  bool _guardando = false;
  File? _imagenSeleccionada; // Aquí guardamos la foto que elija de su galería

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.usuarioActual.nombre);
    _emailController = TextEditingController(text: widget.usuarioActual.email);
    _telefonoController = TextEditingController(text: widget.usuarioActual.telefono);
    _domicilioController = TextEditingController(text: widget.usuarioActual.domicilio);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _domicilioController.dispose();
    super.dispose();
  }

  // Función para abrir la galería y elegir foto
  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // Le bajamos la calidad un poco para que no tarde mil horas en subir
    );

    if (pickedFile != null) {
      setState(() {
        _imagenSeleccionada = File(pickedFile.path);
      });
    }
  }

  Future<void> _guardarPerfil() async {
    setState(() => _guardando = true);
    try {
      String urlFotoFinal = widget.usuarioActual.fotoUrl; // Por defecto dejamos la que ya tenía

      // Si el usuario seleccionó una foto nueva de su galería...
      if (_imagenSeleccionada != null) {
        // Usamos la función de tu compañero para subirla a Storage
        urlFotoFinal = await _firestoreService.subirImagen(
          _imagenSeleccionada!,
          'perfiles', // Se guardará en una carpeta llamada "perfiles"
          'perfil_${widget.usuarioActual.userId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      // Actualizamos los datos en Firestore
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(widget.usuarioActual.userId)
          .update({
        'nombre': _nombreController.text.trim(),
        'email': _emailController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'domicilio': _domicilioController.text.trim(),
        'fotoUrl': urlFotoFinal, // Guardamos el link de la nueva foto (o la vieja si no la cambió)
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Perfil actualizado con éxito!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Regresa a la pantalla principal
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Mi Perfil", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.blue),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Círculo interactivo para la foto
            GestureDetector(
              onTap: _guardando ? null : _seleccionarImagen,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blue[50],
                    // Si seleccionó una foto, mostramos esa. Si no, mostramos la de internet.
                    backgroundImage: _imagenSeleccionada != null
                        ? FileImage(_imagenSeleccionada!) as ImageProvider
                        : (widget.usuarioActual.fotoUrl.isNotEmpty
                        ? NetworkImage(widget.usuarioActual.fotoUrl)
                        : null),
                    child: _imagenSeleccionada == null && widget.usuarioActual.fotoUrl.isEmpty
                        ? const Icon(Icons.person, size: 60, color: Colors.blue)
                        : null,
                  ),
                  // Iconito de cámara para que el usuario sepa que puede picarle
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text("Toca la foto para cambiarla", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 25),

            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: "Nombre completo", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Correo electrónico", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _telefonoController,
              decoration: const InputDecoration(labelText: "Teléfono", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _domicilioController,
              decoration: const InputDecoration(labelText: "Domicilio", border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _guardando ? null : _guardarPerfil,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: _guardando
                    ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text("Subiendo foto...", style: TextStyle(color: Colors.white)),
                  ],
                )
                    : const Text("Guardar Cambios", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}