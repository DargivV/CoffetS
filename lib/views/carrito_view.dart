import 'dart:convert';
import 'dart:io';
import 'package:coffets/controller/carrito_controller.dart';
import 'package:coffets/models/ProductoModel.dart';
import 'package:coffets/views/pedido_detalle_view.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class CarritoView extends StatefulWidget {
  const CarritoView({Key? key}) : super(key: key);

  @override
  State<CarritoView> createState() => _CarritoViewState();
}

class _CarritoViewState extends State<CarritoView> {
  final CarritoController _carrito = CarritoController();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? "";

  String _metodoPagoSeleccionado = "saldo";
  bool _isProcessing = false;
  String _boucherBase64 = "";
  final ImagePicker _picker = ImagePicker();

  Widget _obtenerImagen(String base64Str) {
    if (base64Str.isEmpty) {
      return Container(
          color: const Color(0xFFF1F3F5),
          child: const Icon(Icons.fastfood_rounded, color: Colors.grey, size: 30)
      );
    }
    return Image.memory(base64Decode(base64Str), fit: BoxFit.cover);
  }

  Future<void> _seleccionarBoucher() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _boucherBase64 = base64Encode(bytes);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("📸 ¡Captura del boucher cargada con éxito!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al abrir galería: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _descargarQR() async {
    try {
      bool hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        await Gal.requestAccess();
      }

      final byteData = await rootBundle.load('assets/images/qr_pago.png');
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/qr_cafetin_ugartino.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));

      await Gal.putImage(file.path);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("📥 ¡Código QR guardado en tu galería de fotos!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No se pudo guardar la imagen: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _confirmarPedido() async {
    if (_metodoPagoSeleccionado == "yape_plin" && _boucherBase64.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text("Falta Comprobante", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: const Text("Por favor, sube la captura de pantalla de tu pago por Yape o Plin para poder continuar."),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold))
            )
          ],
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    await _carrito.procesarPedido(
      metodoPago: _metodoPagoSeleccionado,
      comprobanteBase64: _boucherBase64,
      onError: (mensaje) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje), backgroundColor: Colors.red));
      },
      onSuccess: (String idPedidoCreado) async { // <--- AQUÍ RECIBES EL ID

        // Consultamos el documento específico recién creado
        var doc = await FirebaseFirestore.instance.collection('pedidos').doc(idPedidoCreado).get();

        if (doc.exists) {
          var mapaPedido = doc.data() as Map<String, dynamic>;
          mapaPedido['idPedido'] = doc.id; // Inyectamos el ID necesario para la vista

          // Limpiamos carrito antes de navegar
          _carrito.vaciarCarrito();

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => PedidoDetalleView(pedidoData: mapaPedido),
            ),
          );
        }

        setState(() => _isProcessing = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);
    final Color amarilloColor = const Color(0xFFFFCC00);
    final Color fondoGrisClaro = const Color(0xFFF5F7F9); // Tono gris base para romper el "mucho blanco"

    return Scaffold(
      backgroundColor: fondoGrisClaro,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER DEL CAFETÍN (ADAPTADO Y COHERENTE) =================
            Container(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 20.0),
              decoration: BoxDecoration(
                color: vinoColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('usuarios').doc(_uid).snapshots(),
                builder: (context, snapshot) {
                  double saldo = 0.0;
                  if (snapshot.hasData && snapshot.data!.exists) {
                    var data = snapshot.data!.data() as Map<String, dynamic>;
                    saldo = (data['saldoMonedas'] ?? 0.0).toDouble();
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/images/titulo.png',
                              height: 60,
                              fit: BoxFit.contain,
                              errorBuilder: (context, _, __) {
                                return const Text(
                                  "CAFETÍN UGARTINO",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 0.5),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            const Text("Mi carrito 🛒", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text("Revisa tus productos seleccionados", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tarjeta de Saldo Coherente y Estilizada
                      Container(
                        width: 130,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))
                            ]
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text("TU SALDO", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text("S/ ${saldo.toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontSize: 22, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      )
                    ],
                  );
                },
              ),
            ),

            // ================= LISTA ELEMENTOS SELECCIONADOS =================
            Expanded(
              child: _carrito.items.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_basket_outlined, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    const Text("Tu carrito está vacío.\n¡Agrega del catálogo!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 15)),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _carrito.items.length,
                itemBuilder: (context, index) {
                  String key = _carrito.items.keys.elementAt(index);
                  var item = _carrito.items[key]!;
                  ProductoModel prod = item['producto'];
                  int cantidad = item['cantidad'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 3))
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(width: 65, height: 65, child: _obtenerImagen(prod.imagenBase64)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(prod.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text("S/ ${prod.precio.toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text("Stock: ${prod.stock}", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                            ],
                          ),
                        ),
                        // Selectores numéricos de cantidad (+ / -) estilizados
                        Container(
                          decoration: BoxDecoration(
                            color: fondoGrisClaro,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(6),
                                icon: Icon(Icons.remove_circle_outline_rounded, size: 18, color: vinoColor),
                                onPressed: () => setState(() => _carrito.reducirCantidad(prod.idProducto)),
                              ),
                              Text("$cantidad", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(6),
                                icon: Icon(Icons.add_circle_outline_rounded, size: 18, color: vinoColor),
                                onPressed: () => setState(() => _carrito.agregarProducto(prod)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text("S/ ${(prod.precio * cantidad).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                          onPressed: () => setState(() => _carrito.eliminarItem(prod.idProducto)),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),

            // ================= RESUMEN Y MÉTODOS DE PAGO =================
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, -4))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Panel Resumen del Pedido Estilizado en Gris Claro
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: fondoGrisClaro,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Resumen", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.3)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [const Text("Subtotal", style: TextStyle(color: Colors.grey, fontSize: 12)), Text("S/ ${_carrito.subtotal.toStringAsFixed(2)}", style: const TextStyle(fontSize: 12))],
                              ),
                              const SizedBox(height: 4),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [Text("Entrega", style: TextStyle(color: Colors.grey, fontSize: 12)), Text("S/ 0.00", style: TextStyle(fontSize: 12))],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6.0),
                                child: Divider(height: 1),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Total", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text("S/ ${_carrito.total.toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontWeight: FontWeight.w800, fontSize: 15)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Panel Selección de Métodos de Pago
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Método de pago", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.3)),
                            const SizedBox(height: 4),
                            Theme(
                              data: ThemeData(unselectedWidgetColor: Colors.grey),
                              child: Column(
                                children: [
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: const Text("Saldo monedas", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                    value: "saldo",
                                    groupValue: _metodoPagoSeleccionado,
                                    activeColor: vinoColor,
                                    onChanged: (val) => setState(() => _metodoPagoSeleccionado = val!),
                                  ),
                                  RadioListTile<String>(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: const Text("Yape / Plin", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                    value: "yape_plin",
                                    groupValue: _metodoPagoSeleccionado,
                                    activeColor: vinoColor,
                                    onChanged: (val) => setState(() => _metodoPagoSeleccionado = val!),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Desplegable de confirmación Yape/Plin Adaptado
                  if (_metodoPagoSeleccionado == "yape_plin") ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: fondoGrisClaro,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.withOpacity(0.15))
                      ),
                      child: Column(
                        children: [
                          const Text("1. Toca el QR para guardarlo y pagar", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: _descargarQR,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: vinoColor, width: 1.5),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)
                                  ]
                              ),
                              child: Image.asset(
                                "assets/images/qr_pago.png",
                                width: 85,
                                height: 85,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text("Se guardará en tu galería de fotos", style: TextStyle(fontSize: 10, color: Colors.grey)),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Divider(height: 1),
                          ),
                          const Text("2. Sube la captura de la operación", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 36,
                            child: ElevatedButton.icon(
                              onPressed: _seleccionarBoucher,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: vinoColor,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                              ),
                              icon: Icon(Icons.photo_library_rounded, size: 16, color: amarilloColor),
                              label: Text(
                                  _boucherBase64.isEmpty ? "Cargar Boucher" : "✓ Cambiar Boucher",
                                  style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Botones de Acción inferiores estructurados
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => setState(() => _carrito.vaciarCarrito()),
                            icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                            label: const Text("Vaciar", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: vinoColor,
                                side: BorderSide(color: vinoColor, width: 1.2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: (_isProcessing || _carrito.items.isEmpty) ? null : _confirmarPedido,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: amarilloColor,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                            ),
                            child: _isProcessing
                                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: vinoColor, strokeWidth: 2))
                                : Text("Confirmar pedido", style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}