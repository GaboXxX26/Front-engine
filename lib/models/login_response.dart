class LoginResponse {
  final String token;
  final String nombre;
  final String correo;
  final String rol;
  final String empresaId;

  LoginResponse({
    required this.token,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.empresaId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      rol: json['rol'] as String,
      empresaId: json['empresaId'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'nombre': nombre,
      'correo': correo,
      'rol': rol,
      'empresaId': empresaId,
    };
  }
}
