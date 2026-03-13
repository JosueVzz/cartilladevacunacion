import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Agregado para poder eliminar
import '../models/dueno.dart';
import '../models/mascota.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'inicio_page.dart';
import 'gestion_vacunas_page.dart';
import 'editar_usuario_page.dart'; // Importamos la nueva pantalla

class AdminDuenosPage extends StatefulWidget {
  const AdminDuenosPage({Key? key}) : super(key: key);

  @override
  State<AdminDuenosPage> createState() => _AdminDuenosPageState();
}

class _AdminDuenosPageState extends State<AdminDuenosPage> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Panel de Administración",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: StreamBuilder<List<Dueno>>(
        stream: _firestoreService.obtenerUsuarios(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error al cargar usuarios', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            );
          }

          final usuarios = snapshot.data ?? [];

          if (usuarios.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('No hay usuarios registrados', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: usuarios.length,
              itemBuilder: (context, index) {
                return _buildDuenoCard(usuarios[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDuenoCard(Dueno dueno) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Colors.blue[100],
          backgroundImage: dueno.fotoUrl.isNotEmpty ? NetworkImage(dueno.fotoUrl) : null,
          child: dueno.fotoUrl.isEmpty
              ? Text(
            dueno.nombre.isNotEmpty ? dueno.nombre[0].toUpperCase() : '?',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
          )
              : null,
        ),
        title: Text(
          dueno.nombre,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.email, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(dueno.email, style: TextStyle(fontSize: 13, color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            if (dueno.telefono.isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(dueno.telefono, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dueno.esAdmin ? Colors.purple.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                dueno.esAdmin ? 'Administrador' : 'Cliente',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: dueno.esAdmin ? Colors.purple : Colors.green),
              ),
            ),
          ],
        ),
        children: [
          const Divider(),
          // BOTONES DE EDITAR Y ELIMINAR AÑADIDOS AQUÍ
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => EditarUsuarioPage(usuario: dueno)),
                  );
                },
                icon: const Icon(Icons.edit, color: Colors.blue),
                label: const Text("Editar", style: TextStyle(color: Colors.blue)),
              ),
              TextButton.icon(
                onPressed: () => _confirmarEliminacion(dueno),
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text("Eliminar", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          const Text('Mascotas:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 8),
          StreamBuilder<List<Mascota>>(
            stream: _firestoreService.obtenerMascotas(dueno.userId),
            builder: (context, mascotasSnapshot) {
              if (mascotasSnapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))),
                );
              }

              final mascotas = mascotasSnapshot.data ?? [];

              if (mascotas.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('No tiene mascotas registradas', style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic)),
                );
              }

              return Column(
                children: mascotas.map((mascota) => _buildMascotaMiniCard(mascota)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // Función para confirmar y eliminar al usuario
  void _confirmarEliminacion(Dueno dueno) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Usuario'),
        content: Text('¿Estás seguro de que deseas eliminar a ${dueno.nombre}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Cierra el diálogo
              try {
                // Elimina el documento de la base de datos
                await FirebaseFirestore.instance.collection('usuarios').doc(dueno.userId).delete();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario eliminado'), backgroundColor: Colors.red));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotaMiniCard(Mascota mascota) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey[50],
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.orange[100],
          backgroundImage: mascota.fotoUrl.isNotEmpty ? NetworkImage(mascota.fotoUrl) : null,
          child: mascota.fotoUrl.isEmpty ? Text(mascota.iconoTipo, style: const TextStyle(fontSize: 18)) : null,
        ),
        title: Text(mascota.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${mascota.tipo.toUpperCase()} • ${mascota.raza} • ${mascota.edad} años', style: const TextStyle(fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Icons.vaccines, color: Colors.blue),
          tooltip: 'Ver vacunas',
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => GestionVacunasPage(mascota: mascota)));
          },
        ),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => GestionVacunasPage(mascota: mascota)));
        },
      ),
    );
  }

  void _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _authService.logout();
      if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }
}
