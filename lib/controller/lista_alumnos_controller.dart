import 'package:cloud_firestore/cloud_firestore.dart';

class ListaAlumnosController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> obtenerAlumnosStream() {
    return _firestore
        .collection('usuarios')
        .where('rol', isEqualTo: 'alumno')
        .snapshots();
  }

  // Volvemos a buscar por el campo interno 'codigoAlumno'
  Future<QueryDocumentSnapshot?> obtenerDocAlumnoPorCodigo(String codigoQR) async {
    try {
      final QuerySnapshot query = await _firestore
          .collection('usuarios')
          .where('rol', isEqualTo: 'alumno')
          .where('codigoAlumno', isEqualTo: codigoQR.trim()) // Busca la coincidencia exacta
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first; // Retorna el documento completo encontrado
      }
    } catch (e) {
      print("Error buscando alumno por código de campo: $e");
    }
    return null;
  }
}