import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class GestionProductoController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  // Método para seleccionar una imagen desde la galería y transformarla a Base64
  Future<String?> pickImageAsBase64() async {
    try {
      final XFile? selectedImage = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50, // Compresión al 50% para optimizar peso en Firestore
        maxWidth: 400,
      );

      if (selectedImage != null) {
        final File file = File(selectedImage.path);
        final List<int> imageBytes = await file.readAsBytes();
        return base64Encode(imageBytes);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Genera de forma incremental el código (Ej: PROD001, PROD002) basado en la cantidad actual
  Future<String> generarCodigoProductoIncremental() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('catalogo').get();
      int siguienteNumero = snapshot.docs.length + 1;
      // Añade ceros a la izquierda para mantener la estructura PROD00X
      String numeroFormateado = siguienteNumero.toString().padLeft(3, '0');
      return "PROD$numeroFormateado";
    } catch (e) {
      return "PROD001"; // Fallback en caso de error
    }
  }

  // Método centralizado para guardar o actualizar un producto
  Future<void> guardarProducto({
    required String? productoId,
    required String nombre,
    required double precio,
    required int stock,
    required int kcal,
    required String categoria,
    required String imagenBase64,
  }) async {
    final Map<String, dynamic> datosProducto = {
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'kcal': kcal,
      'categoria': categoria,
      'imagenBase64': imagenBase64,
      'actualizadoEn': FieldValue.serverTimestamp(),
    };

    if (productoId != null) {
      // Modo Editar
      await _firestore.collection('catalogo').doc(productoId).update(datosProducto);
    } else {
      // Modo Crear: Generamos el código incremental único para el nuevo producto
      String nuevoCodigo = await generarCodigoProductoIncremental();
      datosProducto['codigoProducto'] = nuevoCodigo;

      await _firestore.collection('catalogo').add(datosProducto);
    }
  }
}