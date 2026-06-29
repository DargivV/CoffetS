import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class MiSaldoView extends StatefulWidget {
  const MiSaldoView({Key? key}) : super(key: key);

  @override
  State<MiSaldoView> createState() => _MiSaldoViewState();
}

class _MiSaldoViewState extends State<MiSaldoView> {
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? "";
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);
  final Color fondoGrisClaro = const Color(0xFFF5F7F9); // Fondo base coherente

  // Lógica intermedia para solicitar el monto antes de abrir la galería
  void _mostrarDialogoMonto(String metodo) {
    final TextEditingController montoController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(
                  metodo == "yape" ? Icons.qr_code_rounded : Icons.pix_rounded,
                  color: metodo == "yape" ? Colors.purple : Colors.cyan
              ),
              const SizedBox(width: 8),
              Text("Monto a recargar", style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Ingresa el monto exacto que has transferido en tu operación financiera.",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: montoController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  decoration: InputDecoration(
                    prefixText: "S/ ",
                    prefixStyle: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 18),
                    hintText: "0.00",
                    filled: true,
                    fillColor: fondoGrisClaro,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.withOpacity(0.2))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: vinoColor, width: 1.5)),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return "Ingresa un monto";
                    final n = double.tryParse(value);
                    if (n == null || n <= 0) return "Ingresa un monto válido";
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: vinoColor,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  double montoIngresado = double.parse(montoController.text);
                  Navigator.pop(context); // Cierra el modal de forma limpia
                  _procesarRecargaDigital(metodo, montoIngresado); // Ejecuta la galería con el monto fijado
                }
              },
              child: Text("Continuar", style: TextStyle(color: amarilloColor, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // Lógica para procesar la intención de recarga por Yape/Plin
  Future<void> _procesarRecargaDigital(String metodo, double monto) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image == null) return;

      setState(() => _isUploading = true);
      final bytes = await image.readAsBytes();
      String boucherBase64 = base64Encode(bytes);

      // Guardamos la recarga incluyendo el monto ingresado en el input anterior
      await FirebaseFirestore.instance.collection('tickets_recarga').add({
        'idAlumno': _uid,
        'fecha': FieldValue.serverTimestamp(),
        'metodo': metodo,
        'comprobantePago': boucherBase64,
        'estado': 'pendiente',
        'monto': monto,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⏳ Ticket generado. El administrador verificará tu captura."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al generar ticket: $e"), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _mostrarAlertaCaja() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [Icon(Icons.storefront_rounded, color: vinoColor), const SizedBox(width: 8), const Text("Recarga en Caja")],
        ),
        content: const Text(
          "Acércate a la caja del cafetín con tu código QR de identificación para depositar tu saldo en efectivo.",
          style: TextStyle(fontSize: 14, height: 1.3),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Entendido", style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoGrisClaro,
      appBar: AppBar(
        title: const Text("Mi Billetera Digital", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: vinoColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CARD DE SALDO SUPERIOR MODERNO
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: vinoColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: vinoColor.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                  ]
              ),
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('usuarios').doc(_uid).snapshots(),
                builder: (context, snapshot) {
                  double saldo = 0.0;
                  if (snapshot.hasData && snapshot.data!.exists) {
                    saldo = (snapshot.data!.get('saldoMonedas') ?? 0.0).toDouble();
                  }
                  return Column(
                    children: [
                      const Text("SALDO DISPONIBLE", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      const SizedBox(height: 6),
                      Text("S/ ${saldo.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                        child: Text("Tu saldo se actualiza al instante ⓘ", style: TextStyle(color: amarilloColor, fontSize: 11, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  );
                },
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.0),
              child: Text("Recarga rápida", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.2)),
            ),
            const SizedBox(height: 12),

            // BOTONES DE RECARGA EN FILA ESTILIZADOS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildBotonRecarga(
                      label: "Yape",
                      sub: "Digital",
                      iconData: Icons.qr_code_rounded,
                      color: Colors.purple,
                      onTap: () => _mostrarDialogoMonto("yape") // Gatilla flujo con input
                  ),
                  _buildBotonRecarga(
                      label: "Plin",
                      sub: "Digital",
                      iconData: Icons.pix_rounded,
                      color: Colors.cyan,
                      onTap: () => _mostrarDialogoMonto("plin") // Gatilla flujo con input
                  ),
                  _buildBotonRecarga(
                      label: "En Caja",
                      sub: "Efectivo",
                      iconData: Icons.account_balance_wallet_rounded,
                      color: vinoColor,
                      onTap: _mostrarAlertaCaja
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.0),
              child: Text("Historial de transacciones", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.2)),
            ),

            // LISTADO DE MOVIMIENTOS REESTILIZADO SIN EXCESO DE BLANCO
            Expanded(
              child: _isUploading
                  ? Center(child: CircularProgressIndicator(color: vinoColor))
                  : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('tickets_recarga')
                    .where('idAlumno', isEqualTo: _uid)
                    .orderBy('fecha', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: vinoColor));
                  if (snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_toggle_off_rounded, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          const Text("No registras movimientos recientes.", style: TextStyle(color: Colors.grey, fontSize: 14)),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var trans = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      String estado = trans['estado'] ?? 'pendiente';
                      double monto = (trans['monto'] ?? 0.0).toDouble();
                      String metodo = trans['metodo'] ?? 'Yape';

                      Color estadoColor = Colors.orange;
                      IconData iconEstado = Icons.hourglass_empty_rounded;
                      if (estado == 'aprobado') { estadoColor = Colors.green; iconEstado = Icons.add_circle_rounded; }
                      if (estado == 'denegado') { estadoColor = Colors.red; iconEstado = Icons.cancel_rounded; }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 3))
                            ]
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: estadoColor.withOpacity(0.1), shape: BoxShape.circle),
                            child: Icon(iconEstado, color: estadoColor, size: 24),
                          ),
                          title: Text("Recarga con ${metodo.toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text(
                              "Estado: ${estado.toUpperCase()}",
                              style: TextStyle(color: estadoColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.3)
                          ),
                          trailing: Text(
                            "+ S/ ${monto.toStringAsFixed(2)}",
                            style: TextStyle(
                                color: estado == 'aprobado' ? Colors.green : Colors.grey[700],
                                fontWeight: FontWeight.w800,
                                fontSize: 15
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonRecarga({required String label, required String sub, required IconData iconData, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.28,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 3))
            ]
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(iconData, color: color, size: 26),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}