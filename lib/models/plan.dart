class Plan {
  final String id;
  final String nombre;
  final double precioMensual;
  final int maxUsuarios;
  final int maxRat;
  final Map<String, dynamic> features;

  Plan({
    required this.id,
    required this.nombre,
    required this.precioMensual,
    required this.maxUsuarios,
    required this.maxRat,
    required this.features,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      precioMensual: (json['precioMensual'] as num?)?.toDouble() ?? 0.0,
      maxUsuarios: (json['maxUsuarios'] as num?)?.toInt() ?? 0,
      maxRat: (json['maxRat'] as num?)?.toInt() ?? 0,
      features: json['features'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precioMensual': precioMensual,
      'maxUsuarios': maxUsuarios,
      'maxRat': maxRat,
      'features': features,
    };
  }
}
