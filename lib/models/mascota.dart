import 'package:cloud_firestore/cloud_firestore.dart';
import 'vacuna.dart';

/// Modelo de datos para una mascota.
/// Contiene toda la información del perfil de la mascota incluyendo
/// datos médicos como enfermedades y medicamentos.
class Mascota {
  final String id;
  final String nombre;
  final String tipo; // perro, gato, otro
  final String raza;
  final int edad;
  final String fotoUrl;
  final String duenoId;
  final String nombrePropietario;
  final List<String> enfermedades;
  final List<String> medicamentos;
  final DateTime fechaRegistro;
  final List<Vacuna> vacunas;

  Mascota({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.raza,
    required this.edad,
    this.fotoUrl = '',
    required this.duenoId,
    required this.nombrePropietario,
    this.enfermedades = const [],
    this.medicamentos = const [],
    DateTime? fechaRegistro,
    this.vacunas = const [],
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  /// Convierte el objeto a un Map para guardarlo en Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'tipo': tipo,
      'raza': raza,
      'edad': edad,
      'fotoUrl': fotoUrl,
      'duenoId': duenoId,
      'nombrePropietario': nombrePropietario,
      'enfermedades': enfermedades,
      'medicamentos': medicamentos,
      'fechaRegistro': Timestamp.fromDate(fechaRegistro),
    };
  }

  /// Crea un objeto Mascota desde un Map de Firestore
  factory Mascota.fromMap(Map<String, dynamic> map, String documentId) {
    return Mascota(
      id: documentId,
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? 'perro',
      raza: map['raza'] ?? '',
      edad: map['edad'] ?? 0,
      fotoUrl: map['fotoUrl'] ?? '',
      duenoId: map['duenoId'] ?? '',
      nombrePropietario: map['nombrePropietario'] ?? '',
      enfermedades: List<String>.from(map['enfermedades'] ?? []),
      medicamentos: List<String>.from(map['medicamentos'] ?? []),
      fechaRegistro: map['fechaRegistro'] != null
          ? (map['fechaRegistro'] as Timestamp).toDate()
          : DateTime.now(),
      vacunas: [],
    );
  }

  /// Crea una copia del objeto con los campos modificados
  Mascota copyWith({
    String? id,
    String? nombre,
    String? tipo,
    String? raza,
    int? edad,
    String? fotoUrl,
    String? duenoId,
    String? nombrePropietario,
    List<String>? enfermedades,
    List<String>? medicamentos,
    DateTime? fechaRegistro,
    List<Vacuna>? vacunas,
  }) {
    return Mascota(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      raza: raza ?? this.raza,
      edad: edad ?? this.edad,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      duenoId: duenoId ?? this.duenoId,
      nombrePropietario: nombrePropietario ?? this.nombrePropietario,
      enfermedades: enfermedades ?? this.enfermedades,
      medicamentos: medicamentos ?? this.medicamentos,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      vacunas: vacunas ?? this.vacunas,
    );
  }

  /// Retorna el ícono apropiado según el tipo de mascota
  String get iconoTipo {
    switch (tipo.toLowerCase()) {
      case 'perro':
        return '🐕';
      case 'gato':
        return '🐈';
      default:
        return '🐾';
    }
  }
}
