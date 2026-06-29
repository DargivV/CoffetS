import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CartaUser extends StatelessWidget {
  const CartaUser({Key? key}) : super(key: key);

  // Widget auxiliar para procesar la foto de perfil en Base64 de forma segura
  Widget _obtenerFotoPerfil(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty || base64Str == '"') {
      return Container(
        color: Colors.white,
        child: const Icon(Icons.person, size: 80, color: Color(0xFF5A001C)),
      );
    }
    try {
      return Image.memory(base64Decode(base64Str), fit: BoxFit.cover);
    } catch (e) {
      return Container(
        color: Colors.white,
        child: const Icon(Icons.broken_image, size: 80, color: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";
    final Color vinoColor = const Color(0xFF5A001C);
    final Color amarilloColor = const Color(0xFFFFCC00);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Carné Digital", style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('usuarios').doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No se pudo cargar la información del alumno."));
          }

          var datos = snapshot.data!.data() as Map<String, dynamic>;

          String nombre = datos['nombre'] ?? 'Alumno';
          String apellido = datos['apellido'] ?? '';
          String codigo = datos['codigoAlumno'] ?? 'N/A';
          String grado = datos['grado'] ?? 'N/A';
          String seccion = datos['seccion'] ?? 'N/A';
          String? fotoBase64 = datos['fotoPerfil'];

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ================= CONTENEDOR FOTOCHECK ESTRUCTURA UCV =================
                  Container(
                    width: 320,
                    height: 460,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          // ---------------- PARTE SUPERIOR BLANCA ----------------
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 220,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 20.0, right: 16.0, top: 24.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Nombres, Apellidos y Código
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nombre.toUpperCase(),
                                          style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          apellido.toUpperCase(),
                                          style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          "CÓDIGO: $codigo",
                                          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Línea divisoria vertical
                                  Container(
                                    width: 1.5,
                                    height: 90,
                                    color: Colors.grey[400],
                                    margin: const EdgeInsets.symmetric(horizontal: 10),
                                  ),
                                  // Código QR Dinámico del Alumno
                                  QrImageView(
                                    data: codigo,
                                    version: QrVersions.auto,
                                    size: 125.0,
                                    gapless: true,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // ---------------- PARTE INFERIOR DE COLOR   ----------------
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 240,
                            child: Container(
                              color: vinoColor,
                              padding: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Bloque Izquierdo: Rol o Tipo de Usuario
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "ALUMNO DE",
                                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w500),
                                      ),
                                      const Text(
                                        "COLEGIO\nUGARTE",
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, height: 1.1),
                                      ),
                                    ],
                                  ),
                                  // Línea Divisoria Inferior
                                  Container(width: 1.5, height: 40, color: amarilloColor),
                                  // Bloque Derecho: Grado y Sección
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Grado y Secc.",
                                        style: TextStyle(color: amarilloColor, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        "$grado - \"$seccion\"",
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // ---------------- FOTO DE PERFIL CIRCULAR CENTRAL INTERSECTADA ----------------
                          Positioned(
                            top: 130,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey[300]!, width: 4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: ClipOval(
                                  child: _obtenerFotoPerfil(fotoBase64),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Presenta este fotocheck digital en los terminales de escaneo del cafetín para consumir o recargar monedas.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}