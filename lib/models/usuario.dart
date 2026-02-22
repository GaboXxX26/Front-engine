class Usuario {
  final String id;
  final String nombre;
  final String apellido;
  final String correo;
  final String rol;
  final bool activo;
  final String? empresaId;
  final String? empresaNombre;
  final String? fechaRegistro;
  final String? fechaActualizacion;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.rol,
    required this.activo,
    this.empresaId,
    this.empresaNombre,
    this.fechaRegistro,
    this.fechaActualizacion,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      correo: json['correo'] ?? '',
      rol: json['rol'] ?? '',
      activo: json['activo'] ?? false,
      empresaId: json['empresaId']
          ?.toString(), // Ensure string if it comes as int
      empresaNombre: json['empresaNombre'],
      fechaRegistro: json['fechaRegistro'],
      fechaActualizacion: json['fechaActualizacion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      'rol': rol,
      'activo': activo,
      'empresaId': empresaId,
      'empresaNombre': empresaNombre,
      'fechaRegistro': fechaRegistro,
      'fechaActualizacion': fechaActualizacion,
    };
  }
}
