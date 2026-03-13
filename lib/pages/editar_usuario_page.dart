import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dueno.dart';

class EditarUsuarioPage extends StatefulWidget {
  final Dueno usuario;

  const EditarUsuarioPage({Key? key, required this.usuario}) : super(key: key);

  @override
  State<EditarUsuarioPage> createState() => _EditarUsuarioPageState();
}

class _EditarUsuarioPageState extends State<EditarUsuarioPage> {
  late TextEditingController _nombreController;
  late TextEditingController _emailController;
  late TextEditingController _telefonoController;
  late bool _esAdmin;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    // Llenamos los campos con los datos actuales del usuario
    _nombreController = TextEditingController(text: widget.usuario.nombre);
    _emailController = TextEditingController(text: widget.usuario.email);
    _telefonoController = TextEditingController(text: widget.usuario.telefono);
    _esAdmin = widget.usuario.esAdmin;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    setState(() => _guardando = true);
    try {
      // Actualizamos los datos directamente en Firebase Firestore
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(widget.usuario.userId)
          .update({
        'nombre': _nombreController.text.trim(),
        'email': _emailController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'rol': _esAdmin ? 'admin' : 'cliente',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datos actualizados correctamente'), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Regresamos a la pantalla anterior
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
      appBar: AppBar(
        title: const Text("Editar Usuario", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.blue),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            const Text("Modifica los datos del usuario:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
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
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text("Es Administrador", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Activa esta opción para darle permisos de administrador."),
              value: _esAdmin,
              activeColor: Colors.purple,
              onChanged: (bool valor) {
                setState(() => _esAdmin = valor);
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _guardando ? null : _guardarCambios,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15)),
              child: _guardando
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Guardar Cambios", style: TextStyle(fontSize: 16, color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}