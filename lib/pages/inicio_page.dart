import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <- Agregamos esta conexión directa
import '../models/mascota.dart';
import '../models/dueno.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'perfil_mascota_page.dart';
import 'gestion_vacunas_page.dart';
import 'editar_perfil_page.dart';

/// Pantalla principal que muestra las mascotas del usuario.
/// Permite crear, ver y gestionar mascotas y sus vacunas.
class InicioPage extends StatefulWidget {
  final bool esAdmin;

  const InicioPage({Key? key, this.esAdmin = false}) : super(key: key);

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  Dueno? _usuarioActual;

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
  }

  // PLAN B: Conexión directa a la base de datos sin pasar por FirestoreService
  Future<void> _cargarDatosUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final docSnapshot = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
        if (docSnapshot.exists && docSnapshot.data() != null) {
          setState(() {
            _usuarioActual = Dueno.fromMap(docSnapshot.data()!, docSnapshot.id);
          });
        }
      } catch (e) {
        print("Error al cargar perfil directamente: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Mis Mascotas",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: widget.esAdmin,
        actions: [
          // Botón de Perfil (SIEMPRE VISIBLE)
          IconButton(
            icon: const Icon(Icons.person, color: Colors.blue, size: 28),
            tooltip: 'Editar Mi Perfil',
            onPressed: () {
              if (_usuarioActual != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditarPerfilPage(usuarioActual: _usuarioActual!),
                  ),
                ).then((_) {
                  // Al regresar, recargamos los datos
                  _cargarDatosUsuario();
                  setState(() {});
                });
              } else {
                // Mensaje por si la app sigue cargando los datos
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cargando perfil, vuelve a intentar en un segundo...')),
                );
                _cargarDatosUsuario();
              }
            },
          ),
          // Botón de cerrar sesión
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Cerrar sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: currentUser == null
          ? _buildNoAuth()
          : StreamBuilder<List<Mascota>>(
        stream: _firestoreService.obtenerMascotas(currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final mascotas = snapshot.data ?? [];

          if (mascotas.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mascotas.length,
              itemBuilder: (context, index) {
                return _buildMascotaCard(mascotas[index]);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarMascota,
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Mascota'),
      ),
    );
  }

  Widget _buildNoAuth() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No has iniciado sesión',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error al cargar mascotas',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pets, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No tienes mascotas registradas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el botón + para agregar tu primera mascota',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _agregarMascota,
            icon: const Icon(Icons.add),
            label: const Text('Agregar Mascota'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotaCard(Mascota mascota) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => _verVacunas(mascota),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue[100],
                backgroundImage: mascota.fotoUrl.isNotEmpty
                    ? NetworkImage(mascota.fotoUrl)
                    : null,
                child: mascota.fotoUrl.isEmpty
                    ? Text(
                  mascota.iconoTipo,
                  style: const TextStyle(fontSize: 35),
                )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mascota.nombre,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildInfoChip(
                          mascota.tipo.toUpperCase(),
                          Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _buildInfoChip(
                          '${mascota.edad} años',
                          Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mascota.raza,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (mascota.enfermedades.isNotEmpty ||
                        mascota.medicamentos.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (mascota.enfermedades.isNotEmpty)
                            _buildMiniChip(
                              Icons.healing,
                              '${mascota.enfermedades.length}',
                              Colors.orange,
                            ),
                          if (mascota.medicamentos.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _buildMiniChip(
                              Icons.medication,
                              '${mascota.medicamentos.length}',
                              Colors.purple,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.vaccines, color: Colors.blue),
                    tooltip: 'Ver vacunas',
                    onPressed: () => _verVacunas(mascota),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.grey),
                    tooltip: 'Editar',
                    onPressed: () => _editarMascota(mascota),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Eliminar',
                    onPressed: () => _confirmarEliminar(mascota),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMiniChip(IconData icon, String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 2),
          Text(
            texto,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _agregarMascota() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PerfilMascotaPage(),
      ),
    );

    if (resultado == true) {
      setState(() {});
    }
  }

  void _editarMascota(Mascota mascota) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PerfilMascotaPage(mascota: mascota),
      ),
    );

    if (resultado == true) {
      setState(() {});
    }
  }

  void _verVacunas(Mascota mascota) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GestionVacunasPage(mascota: mascota),
      ),
    );
  }

  void _confirmarEliminar(Mascota mascota) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Mascota'),
        content: Text(
          '¿Estás seguro de que deseas eliminar a "${mascota.nombre}"?\n\nTambién se eliminarán todas sus vacunas. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _firestoreService.eliminarMascota(mascota.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mascota eliminada'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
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
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    }
  }
}