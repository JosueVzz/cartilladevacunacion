import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mascota.dart';
import '../services/firestore_service.dart';

/// Pantalla para crear o editar el perfil de una mascota.
/// Incluye campos para tipo, nombre, raza, edad, propietario,
/// enfermedades y medicamentos.
class PerfilMascotaPage extends StatefulWidget {
  final Mascota? mascota; // null para crear nueva, objeto para editar

  const PerfilMascotaPage({Key? key, this.mascota}) : super(key: key);

  @override
  State<PerfilMascotaPage> createState() => _PerfilMascotaPageState();
}

class _PerfilMascotaPageState extends State<PerfilMascotaPage> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  final _imagePicker = ImagePicker();

  // Controladores de texto
  final _nombreController = TextEditingController();
  final _razaController = TextEditingController();
  final _edadController = TextEditingController();
  final _propietarioController = TextEditingController();
  final _nuevaEnfermedadController = TextEditingController();
  final _nuevoMedicamentoController = TextEditingController();

  // Variables de estado
  String _tipoSeleccionado = 'Perro';
  List<String> _enfermedades = [];
  List<String> _medicamentos = [];
  File? _imagenSeleccionada;
  String _fotoUrlActual = '';
  bool _guardando = false;

  final List<String> _tiposMascota = ['Perro', 'Gato', 'Otro'];

  @override
  void initState() {
    super.initState();
    // Si estamos editando, cargar los datos existentes
    if (widget.mascota != null) {
      _nombreController.text = widget.mascota!.nombre;
      _razaController.text = widget.mascota!.raza;
      _edadController.text = widget.mascota!.edad.toString();
      _propietarioController.text = widget.mascota!.nombrePropietario;
      _tipoSeleccionado = _capitalizarPrimeraLetra(widget.mascota!.tipo);
      _enfermedades = List.from(widget.mascota!.enfermedades);
      _medicamentos = List.from(widget.mascota!.medicamentos);
      _fotoUrlActual = widget.mascota!.fotoUrl;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _razaController.dispose();
    _edadController.dispose();
    _propietarioController.dispose();
    _nuevaEnfermedadController.dispose();
    _nuevoMedicamentoController.dispose();
    super.dispose();
  }

  String _capitalizarPrimeraLetra(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1).toLowerCase();
  }

  /// Muestra opciones para seleccionar imagen
  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Elegir de la galería'),
              onTap: () {
                Navigator.pop(context);
                _seleccionarImagen(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Tomar una foto'),
              onTap: () {
                Navigator.pop(context);
                _seleccionarImagen(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Selecciona imagen desde galería o cámara
  Future<void> _seleccionarImagen(ImageSource source) async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (imagen != null) {
        setState(() {
          _imagenSeleccionada = File(imagen.path);
        });
      }
    } catch (e) {
      _mostrarError('Error al seleccionar imagen');
    }
  }

  /// Agrega una enfermedad a la lista
  void _agregarEnfermedad() {
    final texto = _nuevaEnfermedadController.text.trim();
    if (texto.isNotEmpty && !_enfermedades.contains(texto)) {
      setState(() {
        _enfermedades.add(texto);
        _nuevaEnfermedadController.clear();
      });
    }
  }

  /// Elimina una enfermedad de la lista
  void _eliminarEnfermedad(String enfermedad) {
    setState(() {
      _enfermedades.remove(enfermedad);
    });
  }

  /// Agrega un medicamento a la lista
  void _agregarMedicamento() {
    final texto = _nuevoMedicamentoController.text.trim();
    if (texto.isNotEmpty && !_medicamentos.contains(texto)) {
      setState(() {
        _medicamentos.add(texto);
        _nuevoMedicamentoController.clear();
      });
    }
  }

  /// Elimina un medicamento de la lista
  void _eliminarMedicamento(String medicamento) {
    setState(() {
      _medicamentos.remove(medicamento);
    });
  }

  /// Guarda la mascota en Firestore
  Future<void> _guardarMascota() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw 'No hay usuario autenticado';
      }

      String fotoUrl = _fotoUrlActual;

      // Subir imagen si se seleccionó una nueva
      if (_imagenSeleccionada != null) {
        fotoUrl = await _firestoreService.subirImagen(
          _imagenSeleccionada!,
          'mascotas',
          '${currentUser.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      final mascota = Mascota(
        id: widget.mascota?.id ?? '',
        nombre: _nombreController.text.trim(),
        tipo: _tipoSeleccionado.toLowerCase(),
        raza: _razaController.text.trim(),
        edad: int.tryParse(_edadController.text) ?? 0,
        fotoUrl: fotoUrl,
        duenoId: currentUser.uid,
        nombrePropietario: _propietarioController.text.trim(),
        enfermedades: _enfermedades,
        medicamentos: _medicamentos,
        fechaRegistro: widget.mascota?.fechaRegistro ?? DateTime.now(),
      );

      if (widget.mascota == null) {
        // Crear nueva mascota
        await _firestoreService.crearMascota(mascota);
        _mostrarExito('Mascota registrada exitosamente');
      } else {
        // Actualizar mascota existente
        await _firestoreService.actualizarMascota(widget.mascota!.id, mascota);
        _mostrarExito('Mascota actualizada exitosamente');
      }

      Navigator.pop(context, true);
    } catch (e) {
      _mostrarError(e.toString());
    } finally {
      setState(() => _guardando = false);
    }
  }

  void _mostrarExito(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.mascota != null;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          esEdicion ? 'Editar Mascota' : 'Nueva Mascota',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blue),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // === FOTO DE LA MASCOTA ===
              Center(
                child: GestureDetector(
                  onTap: _mostrarOpcionesImagen,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.blue[100],
                        backgroundImage: _imagenSeleccionada != null
                            ? FileImage(_imagenSeleccionada!)
                            : (_fotoUrlActual.isNotEmpty
                                ? NetworkImage(_fotoUrlActual) as ImageProvider
                                : null),
                        child: (_imagenSeleccionada == null &&
                                _fotoUrlActual.isEmpty)
                            ? Icon(Icons.pets,
                                size: 50, color: Colors.blue[400])
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Toca para añadir foto',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
              const SizedBox(height: 24),

              // === TIPO DE MASCOTA ===
              _buildSeccionTitulo('Tipo de mascota'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _tipoSeleccionado,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
                    items: _tiposMascota.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo,
                        child: Row(
                          children: [
                            Text(
                              tipo == 'Perro'
                                  ? '🐕'
                                  : (tipo == 'Gato' ? '🐈' : '🐾'),
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 10),
                            Text(tipo),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _tipoSeleccionado = value!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // === NOMBRE ===
              _buildSeccionTitulo('Nombre de la mascota'),
              _buildCampoTexto(
                controller: _nombreController,
                hint: 'Ej: Max, Luna, Firulais',
                icon: Icons.pets,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  if (value.length > 50) {
                    return 'El nombre no puede tener más de 50 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // === RAZA ===
              _buildSeccionTitulo('Raza'),
              _buildCampoTexto(
                controller: _razaController,
                hint: 'Ej: Labrador, Siamés, Mestizo',
                icon: Icons.category,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La raza es obligatoria';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // === EDAD ===
              _buildSeccionTitulo('Edad (años)'),
              _buildCampoTexto(
                controller: _edadController,
                hint: 'Ej: 3',
                icon: Icons.cake,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La edad es obligatoria';
                  }
                  final edad = int.tryParse(value);
                  if (edad == null || edad < 0 || edad > 30) {
                    return 'Ingresa una edad válida (0-30 años)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // === NOMBRE DEL PROPIETARIO ===
              _buildSeccionTitulo('Nombre del propietario'),
              _buildCampoTexto(
                controller: _propietarioController,
                hint: 'Ej: Juan Pérez',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre del propietario es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // === ENFERMEDADES ===
              _buildSeccionTitulo('Enfermedades'),
              _buildSeccionLista(
                items: _enfermedades,
                controller: _nuevaEnfermedadController,
                onAgregar: _agregarEnfermedad,
                onEliminar: _eliminarEnfermedad,
                hintAgregar: 'Nueva enfermedad',
                iconoAgregar: Icons.healing,
                colorChip: Colors.orange,
              ),
              const SizedBox(height: 24),

              // === MEDICAMENTOS ===
              _buildSeccionTitulo('Medicamentos'),
              _buildSeccionLista(
                items: _medicamentos,
                controller: _nuevoMedicamentoController,
                onAgregar: _agregarMedicamento,
                onEliminar: _eliminarMedicamento,
                hintAgregar: 'Nuevo medicamento',
                iconoAgregar: Icons.medication,
                colorChip: Colors.green,
              ),
              const SizedBox(height: 32),

              // === BOTÓN GUARDAR ===
              ElevatedButton(
                onPressed: _guardando ? null : _guardarMascota,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 3,
                ),
                child: _guardando
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        esEdicion ? 'Guardar Cambios' : 'Registrar Mascota',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Construye el título de una sección
  Widget _buildSeccionTitulo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  /// Construye un campo de texto con estilo consistente
  Widget _buildCampoTexto({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  /// Construye una sección de lista con chips (enfermedades/medicamentos)
  Widget _buildSeccionLista({
    required List<String> items,
    required TextEditingController controller,
    required VoidCallback onAgregar,
    required Function(String) onEliminar,
    required String hintAgregar,
    required IconData iconoAgregar,
    required Color colorChip,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lista de chips
          if (items.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                return Chip(
                  label: Text(
                    item,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: colorChip,
                  deleteIcon: const Icon(Icons.close,
                      color: Colors.white, size: 18),
                  onDeleted: () => onEliminar(item),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
          // Campo para agregar nuevo
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: hintAgregar,
                    prefixIcon: Icon(iconoAgregar, color: colorChip),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => onAgregar(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onAgregar,
                icon: const Icon(Icons.add_circle, color: Colors.blue, size: 32),
              ),
            ],
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'No hay elementos registrados',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}
