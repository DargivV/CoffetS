import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecargarAlumnoView extends StatefulWidget {
  final String alumnoId;
  final Map<String, dynamic> alumnoData;

  const RecargarAlumnoView({
    Key? key,
    required this.alumnoId,
    required this.alumnoData
  }) : super(key: key);

  @override
  State<RecargarAlumnoView> createState() => _RecargarAlumnoViewState();
}

class _RecargarAlumnoViewState extends State<RecargarAlumnoView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _montoCtrl = TextEditingController();
  bool _isProcessing = false;

  void _mostrarAdvertenciaConfirmacion() {
    if (!_formKey.currentState!.validate()) return;

    final double montoAAfadir = double.parse(_montoCtrl.text.trim());
    final Color vinoColor = const Color(0xFF5A001C);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text("Confirmar Recarga", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "¿Estás seguro de que deseas añadir este saldo?",
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Alumno:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                        Text(
                          "${widget.alumnoData['nombre']} ${widget.alumnoData['apellido'] ?? ''}",
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Monto a sumar:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                        Text(
                          "+ S/ ${montoAAfadir.toStringAsFixed(2)}",
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "⚠️ Esta acción modificará el saldo del estudiante inmediatamente y no se puede deshacer.",
                style: TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _procesarRecarga(montoAAfadir);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: vinoColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Sí, Recargar", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Lógica para actualizar el saldo  Firestore   Transacción (seguridad hilos)
  void _procesarRecarga(double monto) async {
    setState(() => _isProcessing = true);

    final DocumentReference alumnoRef =
    FirebaseFirestore.instance.collection('usuarios').doc(widget.alumnoId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(alumnoRef);

        if (!snapshot.exists) {
          throw Exception("El alumno no existe en la base de datos.");
        }


        double saldoActual = (snapshot.get('saldoMonedas') ?? 0.0).toDouble();
        double nuevoSaldo = saldoActual + monto;


        transaction.update(alumnoRef, {'saldoMonedas': nuevoSaldo});


        DocumentReference nuevoTicketRef = FirebaseFirestore.instance.collection('tickets_recarga').doc();
        transaction.set(nuevoTicketRef, {
          'idAlumno': widget.alumnoId,
          'monto': monto,
          'estado': 'aprobado',
          'fecha': FieldValue.serverTimestamp(),
          'metodo': 'Efectivo / Admin',
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✨ Saldo recargado exitosamente"), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Regresa a la lista de alumnos
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al procesar la recarga: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);
    double saldoActual = (widget.alumnoData['saldo'] ?? 0.0).toDouble();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Añadir Saldo", style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // detalle de alumno

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: vinoColor.withOpacity(0.1),
                        child: Text(
                          widget.alumnoData['nombre']?[0].toUpperCase() ?? 'A',
                          style: TextStyle(color: vinoColor, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${widget.alumnoData['nombre']} ${widget.alumnoData['apellido'] ?? ''}",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Grado: ${widget.alumnoData['grado'] ?? 'N/A'} - ${widget.alumnoData['seccion'] ?? 'N/A'}",
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // SSALDO ACTUAL OCNTAINER
              const Text("SALDO ACTUAL DEL ESTUDIANTE", style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                "S/ ${saldoActual.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: vinoColor),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(),
              ),
    //AÑADIOR SALDO
              const Text("MONTO A RECARGAR", style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _montoCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  prefixText: "S/ ",
                  hintText: "0.00",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return "Ingresa un monto";
                  final monto = double.tryParse(val.trim());
                  if (monto == null || monto <= 0) return "Ingresa un monto válido mayor a 0";
                  return null;
                },
              ),
              const SizedBox(height: 32),


              ElevatedButton(
                onPressed: _mostrarAdvertenciaConfirmacion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFCC00),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                    "Proceder a Recargar",
                    style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 15)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}