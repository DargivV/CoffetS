import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecargaDetalleAdminView extends StatefulWidget {
  final String ticketId;
  final Map<String, dynamic> data;

  const RecargaDetalleAdminView({super.key, required this.ticketId, required this.data});

  @override
  State<RecargaDetalleAdminView> createState() => _RecargaDetalleAdminViewState();
}

class _RecargaDetalleAdminViewState extends State<RecargaDetalleAdminView> {
  bool _isProcessing = false;

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);
  final Color fondoGrisClaro = const Color(0xFFF5F7F9);


  void _aprobarRecarga(BuildContext context) async {
    setState(() => _isProcessing = true);

    final String idAlumno = widget.data['idAlumno'] ?? '';
    final double monto = (widget.data['monto'] ?? 0.0).toDouble();

    if (idAlumno.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: ID de alumno no válido"), backgroundColor: Colors.red),
      );
      setState(() => _isProcessing = false);
      return;
    }

    final DocumentReference alumnoRef = FirebaseFirestore.instance.collection('usuarios').doc(idAlumno);
    final DocumentReference ticketRef = FirebaseFirestore.instance.collection('tickets_recarga').doc(widget.ticketId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot alumnoSnap = await transaction.get(alumnoRef);

        if (alumnoSnap.exists) {
          var datosAlumno = alumnoSnap.data() as Map<String, dynamic>;
          double saldoActual = (datosAlumno['saldoMonedas'] ?? 0.0).toDouble();
          transaction.update(alumnoRef, {'saldoMonedas': saldoActual + monto});
        }
        transaction.update(ticketRef, {'estado': 'aprobado'});
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✨ Saldo recargado con éxito en la cuenta del alumno"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error en la transacción: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }


  void _rechazarRecarga(BuildContext context) async {
    setState(() => _isProcessing = true);

    try {
      await FirebaseFirestore.instance.collection('tickets_recarga').doc(widget.ticketId).update({
        'estado': 'denegado',
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("❌ Solicitud de recarga rechazada"),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al rechazar: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // Helper para renderizar la captura adjunta de Yape/Plin de forma segura
  Widget _renderizarBoucher(String base64Str) {
    if (base64Str.isEmpty || base64Str.length < 50) {
      return Container(
        height: 180,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported_rounded, size: 40, color: Colors.grey),
              SizedBox(height: 6),
              Text("Sin comprobante adjunto", style: TextStyle(color: Colors.grey, fontSize: 12))
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.memory(base64Decode(base64Str), height: 300, fit: BoxFit.contain),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double monto = (widget.data['monto'] ?? 0.0).toDouble();
    // Tomamos el nombre resuelto de la colección 'usuarios' enviado desde la pantalla anterior
    final String nombreRealAlumno = widget.data['nombre'] ?? 'Alumno Desconocido';
    final String metodoPago = widget.data['metodo'] ?? 'N/A';

    return Scaffold(
      backgroundColor: fondoGrisClaro,
      appBar: AppBar(
        title: const Text("Detalle de Recarga", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: _isProcessing
          ? Center(child: CircularProgressIndicator(color: vinoColor))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Panel informativo del Alumno
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 3))]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("SOLICITANTE", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5)),
                  const SizedBox(height: 6),
                  Text(nombreRealAlumno, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text("Método: ", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text(metodoPago.toUpperCase(), style: TextStyle(color: vinoColor, fontSize: 13, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tarjeta Destacada del Monto
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: amarilloColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: amarilloColor.withOpacity(0.4), width: 1.5),
              ),
              child: Column(
                children: [
                  const Text("MONTO SOLICITADO A CARGAR", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black54, fontSize: 12, letterSpacing: 0.2)),
                  const SizedBox(height: 6),
                  Text(
                      "S/ ${monto.toStringAsFixed(2)}",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: vinoColor)
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text("Comprobante de Operación:", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 10),

            // Renderizado centrado del Boucher
            Center(child: _renderizarBoucher(widget.data['comprobantePago'] ?? '')),
            const SizedBox(height: 32),

            // Fila de doble acción: Rechazar u Otorgar el saldo
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _rechazarRecarga(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                    label: const Text("Rechazar", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _aprobarRecarga(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text("Abonar Saldo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}