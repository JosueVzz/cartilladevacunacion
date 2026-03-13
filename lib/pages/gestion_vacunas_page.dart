import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mascota.dart';
import '../models/vacuna.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class GestionVacunasPage extends StatefulWidget {
  final Mascota mascota;

  const GestionVacunasPage({Key? key, required this.mascota}) : super(key: key);

  @override
  State<GestionVacunasPage> createState() => _GestionVacunasPageState();
}

class _GestionVacunasPageState extends State<GestionVacunasPage> {
  final FirestoreService _firestoreService = FirestoreService();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Vacunas',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blue),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildHeaderMascota(),
          Expanded(
            child: StreamBuilder<List<Vacuna>>(
              stream: _firestoreService.obtenerVacunas(widget.mascota.id),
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
                        Text('Error al cargar vacunas', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                final vacunas = snapshot.data ?? [];
                if (vacunas.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vacunas.length,
                  itemBuilder: (context, index) => _buildVacunaCard(vacunas[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogVacuna(null),
        backgroundColor: Colors.blue,
        icon: const Icon(Icons.add),
        label: const Text('Agregar Vacuna'),
      ),
    );
  }

  Widget _buildHeaderMascota() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.blue[100],
            backgroundImage: widget.mascota.fotoUrl.isNotEmpty ? NetworkImage(widget.mascota.fotoUrl) : null,
            child: widget.mascota.fotoUrl.isEmpty ? Text(widget.mascota.iconoTipo, style: const TextStyle(fontSize: 30)) : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.mascota.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 4),
                Text('${widget.mascota.tipo.toUpperCase()} • ${widget.mascota.raza}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                Text('Propietario: ${widget.mascota.nombrePropietario}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              ],
            ),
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
          Icon(Icons.vaccines, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No hay vacunas registradas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildVacunaCard(Vacuna vacuna) {
    Color colorEstado = vacuna.vencida ? Colors.red : (vacuna.proximaAVencer ? Colors.orange : Colors.green);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(vacuna.nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Icon(vacuna.vencida ? Icons.warning : Icons.check_circle, color: colorEstado),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(child: _buildInfoFecha('Aplicación', _dateFormat.format(vacuna.fechaAplicacion), Icons.event, Colors.blue)),
                Expanded(child: _buildInfoFecha('Reaplicación', _dateFormat.format(vacuna.fechaReaplicacion), Icons.event_repeat, colorEstado)),
              ],
            ),
            const SizedBox(height: 8),
            Text('👨‍⚕️ Veterinario: ${vacuna.veterinario}'),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarDialogVacuna(vacuna)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmarEliminar(vacuna)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoFecha(String label, String fecha, IconData icono, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Row(children: [Icon(icono, size: 16, color: color), const SizedBox(width: 4), Text(fecha, style: TextStyle(fontWeight: FontWeight.bold, color: color))]),
      ],
    );
  }

  void _mostrarDialogVacuna(Vacuna? vacuna) {
    final esEdicion = vacuna != null;
    final nombreController = TextEditingController(text: vacuna?.nombre ?? '');
    final veterinarioController = TextEditingController(text: vacuna?.veterinario ?? '');
    final loteController = TextEditingController(text: vacuna?.lote ?? '');
    final notasController = TextEditingController(text: vacuna?.notas ?? '');
    DateTime fechaAplicacion = vacuna?.fechaAplicacion ?? DateTime.now();
    DateTime fechaReaplicacion = vacuna?.fechaReaplicacion ?? DateTime.now().add(const Duration(days: 365));

    final formKey = GlobalKey<FormState>();
    bool guardando = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(esEdicion ? 'Editar Vacuna' : 'Nueva Vacuna', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre de la vacuna *', prefixIcon: Icon(Icons.vaccines)),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),
                _buildSelectorFecha(context: context, label: 'Fecha de aplicación', fecha: fechaAplicacion, icono: Icons.event, onChanged: (d) => setModalState(() => fechaAplicacion = d)),
                const SizedBox(height: 16),
                _buildSelectorFecha(context: context, label: 'Fecha de reaplicación', fecha: fechaReaplicacion, icono: Icons.event_repeat, onChanged: (d) => setModalState(() => fechaReaplicacion = d), fechaMinima: fechaAplicacion),
                const SizedBox(height: 16),
                TextFormField(
                  controller: veterinarioController,
                  decoration: const InputDecoration(labelText: 'Veterinario *', prefixIcon: Icon(Icons.medical_services)),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: guardando ? null : () async {
                    if (!formKey.currentState!.validate()) return;
                    setModalState(() => guardando = true);
                    try {
                      final nuevaVacuna = Vacuna(
                        id: vacuna?.id ?? '',
                        nombre: nombreController.text.trim(),
                        fechaAplicacion: fechaAplicacion,
                        fechaReaplicacion: fechaReaplicacion,
                        veterinario: veterinarioController.text.trim(),
                        lote: loteController.text.trim(),
                        notas: notasController.text.trim(),
                      );

                      if (esEdicion) {
                        await _firestoreService.actualizarVacuna(widget.mascota.id, vacuna!.id, nuevaVacuna);
                      } else {
                        await _firestoreService.agregarVacuna(widget.mascota.id, nuevaVacuna);
                      }

                      await NotificationService.programarAlerta(
                          fechaReaplicacion,
                          widget.mascota.nombre,
                          nombreController.text.trim()
                      );

                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                    } finally {
                      setModalState(() => guardando = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: guardando ? const CircularProgressIndicator(color: Colors.white) : Text(esEdicion ? 'Guardar Cambios' : 'Agregar Vacuna'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorFecha({required BuildContext context, required String label, required DateTime fecha, required IconData icono, required Function(DateTime) onChanged, DateTime? fechaMinima}) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(context: context, initialDate: fecha, firstDate: fechaMinima ?? DateTime(2000), lastDate: DateTime(2100), locale: const Locale('es', 'ES'));
        if (d != null) onChanged(d);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icono), border: const OutlineInputBorder()),
        child: Text(_dateFormat.format(fecha)),
      ),
    );
  }

  void _confirmarEliminar(Vacuna vacuna) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar'),
        content: const Text('¿Borrar esta vacuna?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(onPressed: () async {
            await _firestoreService.eliminarVacuna(widget.mascota.id, vacuna.id);
            Navigator.pop(context);
          }, child: const Text('Sí')),
        ],
      ),
    );
  }
}