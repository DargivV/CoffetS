class UsuarioModel {
  String uid;
  String nombre;
  String apellido;
  String correo;
  String telefono;
  String codigoAlumno;
  String grado;
  String seccion;
  String rol; // 'alumno', 'profesor', 'admin'
  double saldoMonedas;
  String fotoPerfil; // String largo en formato Base64

  UsuarioModel({
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.telefono,
    required this.codigoAlumno,
    required this.grado,
    required this.seccion,
    this.rol = 'alumno', // Por defecto se registra como alumno
    this.saldoMonedas = 0.0,
    this.fotoPerfil = '',
  });

  // Convertir un documento de Firestore (Map) a objeto Dart
  factory UsuarioModel.fromJson(Map<String, dynamic> json, String documentId) {
    return UsuarioModel(
      uid: documentId,
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      correo: json['correo'] ?? '',
      telefono: json['telefono'] ?? '',
      codigoAlumno: json['codigoAlumno'] ?? '',
      grado: json['grado'] ?? '',
      seccion: json['seccion'] ?? '',
      rol: json['rol'] ?? 'alumno',
      saldoMonedas: (json['saldoMonedas'] ?? 0.0).toDouble(),
      fotoPerfil: json['fotoPerfil'] ?? '',
    );
  }

  // Convertir objeto Dart a Map para guardarlo en Firestore
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      'telefono': telefono,
      'codigoAlumno': codigoAlumno,
      'grado': grado,
      'seccion': seccion,
      'rol': rol,
      'saldoMonedas': saldoMonedas,
      'fotoPerfil': fotoPerfil,
    };
  }
}