import 'package:airo_argus/models/plan.dart';

class Empresa {
  final String id;
  final String razonSocial;
  final String ruc;
  final String direccion;
  final String telefono;
  final String correo;
  final String? createdAt;
  final String? updatedAt;
  final Suscripcion? suscripcion;

  // UI Helper fields (mapped from suscripcion or mocked)
  final int activeUsers;

  Empresa({
    required this.id,
    required this.razonSocial,
    required this.ruc,
    required this.direccion,
    required this.telefono,
    required this.correo,
    this.createdAt,
    this.updatedAt,
    this.suscripcion,
    this.activeUsers = 0,
  });

  // Getters for UI compatibility
  String get plan => suscripcion?.plan.nombre ?? 'Sin Plan';
  String get complianceStatus => suscripcion?.estado ?? 'Desconocido';

  factory Empresa.fromJson(Map<String, dynamic> json) {
    // Parse nested suscripcion if present
    Suscripcion? suscripcionObj;
    if (json['suscripcion'] != null) {
      suscripcionObj = Suscripcion.fromJson(json['suscripcion']);
    }

    // Mock active users if not present (UI req)
    final int mockUsers =
        ((json['activeUsers'] as num?)?.toInt() ??
        (DateTime.now().millisecond % 50) + 1);

    return Empresa(
      id: json['id'] ?? '',
      razonSocial: json['razonSocial'] ?? '',
      ruc: json['ruc'] ?? '',
      direccion: json['direccion'] ?? '',
      telefono: json['telefono'] ?? '',
      correo: json['correo'] ?? '',
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      suscripcion: suscripcionObj,
      activeUsers: (json['activeUsers'] as num?)?.toInt() ?? mockUsers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'razonSocial': razonSocial,
      'ruc': ruc,
      'direccion': direccion,
      'telefono': telefono,
      'correo': correo,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'suscripcion': suscripcion?.toJson(),
      'activeUsers': activeUsers,
    };
  }
}

class Suscripcion {
  final String id;
  final Plan plan;
  final String empresaId;
  final String empresaRazonSocial;
  final String fechaInicio;
  final String fechaFin;
  final String estado;

  Suscripcion({
    required this.id,
    required this.plan,
    required this.empresaId,
    required this.empresaRazonSocial,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
  });

  factory Suscripcion.fromJson(Map<String, dynamic> json) {
    return Suscripcion(
      id: json['id'] ?? '',
      plan: Plan.fromJson(json['plan'] ?? {}),
      empresaId: json['empresaId']?.toString() ?? '',
      empresaRazonSocial: json['empresaRazonSocial'] ?? '',
      fechaInicio: json['fechaInicio'] ?? '',
      fechaFin: json['fechaFin'] ?? '',
      estado: json['estado'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan': plan.toJson(),
      'empresaId': empresaId,
      'empresaRazonSocial': empresaRazonSocial,
      'fechaInicio': fechaInicio,
      'fechaFin': fechaFin,
      'estado': estado,
    };
  }
}
