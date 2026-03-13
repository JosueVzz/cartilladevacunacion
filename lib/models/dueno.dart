/// Modelo de datos para un dueño/usuario del sistema.
/// Se vincula con Firebase Auth mediante el campo userId.
class Dueno {
  final String id;
  final String userId; // ID de Firebase Auth
  final String nombre;
  final String email;
  final String telefono;
  final String domicilio;
  final String fotoUrl;
  final String rol; // 'cliente' o 'admin'
  final DateTime fechaRegistro;

  Dueno({
    required this.id,
    required this.userId,
    required this.nombre,
    required this.email,
    this.telefono = '',
    this.domicilio = '',
    this.fotoUrl = '',
    this.rol = 'cliente',
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  /// Convierte el objeto a un Map para guardarlo en Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'domicilio': domicilio,
      'fotoUrl': fotoUrl,
      'rol': rol,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  /// Crea un objeto Dueno desde un Map de Firestore
  factory Dueno.fromMap(Map<String, dynamic> map, String documentId) {
    return Dueno(
      id: documentId,
      userId: map['userId'] ?? '',
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'] ?? '',
      domicilio: map['domicilio'] ?? '',
      fotoUrl: map['fotoUrl'] ?? '',
      rol: map['rol'] ?? 'cliente',
      fechaRegistro: map['fechaRegistro'] != null
          ? DateTime.parse(map['fechaRegistro'])
          : DateTime.now(),
    );
  }

  /// Crea una copia del objeto con los campos modificados
  Dueno copyWith({
    String? id,
    String? userId,
    String? nombre,
    String? email,
    String? telefono,
    String? domicilio,
    String? fotoUrl,
    String? rol,
    DateTime? fechaRegistro,
  }) {
    return Dueno(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      domicilio: domicilio ?? this.domicilio,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      rol: rol ?? this.rol,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  /// Verifica si el usuario es administrador
  bool get esAdmin => rol == 'admin';
}
