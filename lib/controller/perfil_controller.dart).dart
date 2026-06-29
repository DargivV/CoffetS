import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PerfilController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  String get currentUserUid => _auth.currentUser?.uid ?? "";

  // Stream en tiempo real de los datos del usuario logueado
  Stream<DocumentSnapshot> obtenerDatosUsuarioStream() {
    return _firestore.collection('usuarios').doc(currentUserUid).snapshots();
  }

  // Lógica para procesar la foto en Base64 desde Firestore o Asset por defecto
  Widget obtenerWidgetFotoPerfil(String? base64Str, Color vinoColor) {
    if (base64Str == null || base64Str.isEmpty || base64Str == '"') {
      return Image.asset(
        'assets/images/default_avatar.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(Icons.person, size: 40, color: vinoColor),
      );
    }
    try {
      return Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
      );
    } catch (e) {
      return const Icon(Icons.broken_image, size: 30, color: Colors.red);
    }
  }

  // Selecciona la imagen, la convierte a Base64 y actualiza Firebase instantáneamente
  Future<bool> actualizarFotoPerfil() async {
    try {
      final XFile? imagenSeleccionada = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 45, // Ajustado para optimizar el almacenamiento del string en Firestore
        maxWidth: 350,
      );

      if (imagenSeleccionada != null) {
        final File archivoFile = File(imagenSeleccionada.path);
        final List<int> bytesImagen = await archivoFile.readAsBytes();
        String base64Str = base64Encode(bytesImagen);

        if (currentUserUid.isNotEmpty) {
          await _firestore
              .collection('usuarios')
              .doc(currentUserUid)
              .update({'fotoPerfil': base64Str});
          return true;
        }
      }
    } catch (e) {
      print("Error al actualizar la foto de perfil: $e");
    }
    return false;
  }
}