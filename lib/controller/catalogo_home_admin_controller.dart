import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CatalogoHomeAdminController {
  // Instancia de Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream que filtra los productos por la categoría seleccionada
  Stream<QuerySnapshot> obtenerProductosPorCategoria(String categoria) {
    return _firestore
        .collection('catalogo')
        .where('categoria', isEqualTo: categoria)
        .snapshots();
  }

  // Lógica de renderizado de imagen desacoplada de la UI principal
  Widget obtenerImagenProducto(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) {
      return Image.asset(
        'assets/images/default_food.png',
        fit: BoxFit.cover,
      );
    }
    try {
      return Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
      );
    } catch (e) {
      return Image.asset(
        'assets/images/default_food.png',
        fit: BoxFit.cover,
      );
    }
  }
}