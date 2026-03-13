import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de datos para una vacuna aplicada a una mascota.
/// Incluye información de la fecha de aplicación y reaplicación.
class Vacuna {
  final String id;
  final String nombre;
  final DateTime fechaAplicacion;
  final DateTime fechaReaplicacion;
  final String veterinario;
  final String lote;
  final String notas;

  Vacuna({
    required this.id,
    required this.nombre,
    required this.fechaAplicacion,
    required this.fechaReaplicacion,
    required this.veterinario,
    this.lote = '',
    this.notas = '',
  });

  /// Convierte el objeto a un Map para guardarlo en Firestore
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'fechaAplicacion': Timestamp.fromDate(fechaAplicacion),
      'fechaReaplicacion': Timestamp.fromDate(fechaReaplicacion),
      'veterinario': veterinario,
      'lote': lote,
      'notas': notas,
    };
  }

  /// Crea un objeto Vacuna desde un Map de Firestore
  factory Vacuna.fromMap(Map<String, dynamic> map, String documentId) {
    return Vacuna(
      id: documentId,
      nombre: map['nombre'] ?? '',
      fechaAplicacion: map['fechaAplicacion'] != null
          ? (map['fechaAplicacion'] as Timestamp).toDate()
          : DateTime.now(),
      fechaReaplicacion: map['fechaReaplicacion'] != null
          ? (map['fechaReaplicacion'] as Timestamp).toDate()
          : DateTime.now(),
      veterinario: map['veterinario'] ?? '',
      lote: map['lote'] ?? '',
      notas: map['notas'] ?? '',
    );
  }

  /// Crea una copia del objeto con los campos modificados
  Vacuna copyWith({
    String? id,
    String? nombre,
    DateTime? fechaAplicacion,
    DateTime? fechaReaplicacion,
    String? veterinario,
    String? lote,
    String? notas,
  }) {
    return Vacuna(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      fechaAplicacion: fechaAplicacion ?? this.fechaAplicacion,
      fechaReaplicacion: fechaReaplicacion ?? this.fechaReaplicacion,
      veterinario: veterinario ?? this.veterinario,
      lote: lote ?? this.lote,
      notas: notas ?? this.notas,
    );
  }

  /// Verifica si la fecha de reaplicación es válida
  bool get fechaReaplicacionValida {
    return fechaReaplicacion.isAfter(fechaAplicacion);
  }

  /// Calcula los días restantes para la reaplicación
  int get diasParaReaplicacion {
    return fechaReaplicacion.difference(DateTime.now()).inDays;
  }

  /// Verifica si la vacuna está próxima a vencer (menos de 30 días)
  bool get proximaAVencer {
    final dias = diasParaReaplicacion;
    return dias >= 0 && dias <= 30;
  }

  /// Verifica si la vacuna ya venció
  bool get vencida {
    return diasParaReaplicacion < 0;
  }
}
