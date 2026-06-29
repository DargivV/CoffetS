import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PedidoDetalleView extends StatefulWidget {
  final Map<String, dynamic> pedidoData;
  final bool esAdmin; // Nuevo parámetro de control para el rol de Ingeniería de Sistemas

  const PedidoDetalleView({
    Key? key,
    required this.pedidoData,
    this.esAdmin = false, // Por defecto es falso para proteger la UI del alumno
  }) : super(key: key);

  @override
  State<PedidoDetalleView> createState() => _PedidoDetalleViewState();
}

class _PedidoDetalleViewState extends State<PedidoDetalleView> {
  late String _estadoActual;
  bool _actualizando = false;

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);
  final Color fondoGrisClaro = const Color(0xFFF5F7F9);

  @override
  void initState() {
    super.initState();

    // Control por defecto: Si es Yape/Plin y viene vacío, forzar visualmente a 'pendiente'
    String metodoPago = widget.pedidoData['metodoPago'] ?? 'saldo';
    String estadoInicial = widget.pedidoData['estado'] ?? 'pendiente';

    if (metodoPago == 'yape_plin' && widget.pedidoData['estado'] == null) {
      _estadoActual = 'pendiente';
    } else {
      _estadoActual = estadoInicial;
    }
  }

  Future<void> _actualizarEstadoPedido(String nuevoEstado) async {
    // Si por alguna razón un alumno burla la UI, el método bloquea la ejecución
    if (!widget.esAdmin) return;

    String idPedido = widget.pedidoData['idPedido'] ?? '';
    if (idPedido.isEmpty) return;

    setState(() {
      _estadoActual = nuevoEstado;
      _actualizando = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('pedidos')
          .doc(idPedido)
          .update({'estado': nuevoEstado});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Estado actualizado a ${nuevoEstado.toUpperCase()} 🌟"),
          backgroundColor: _obtenerColorEstado(nuevoEstado),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint("Error al actualizar estado: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al guardar en la base de datos"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _actualizando = false);
    }
  }

  Color _obtenerColorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return amarilloColor;
      case 'recibido':
        return const Color(0xFFD32F2F);
      case 'preparado':
        return const Color(0xFF1976D2);
      case 'recoger':
        return const Color(0xFF388E3C);
      case 'entregado':
        return const Color(0xFF78909C);
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    String fechaFormateada = "Cargando fecha...";
    if (widget.pedidoData['fecha'] != null) {
      var timestamp = widget.pedidoData['fecha'];
      if (timestamp is DateTime) {
        fechaFormateada = DateFormat('dd/MM/yyyy hh:mm a').format(timestamp);
      } else {
        fechaFormateada = DateFormat('dd/MM/yyyy hh:mm a').format(timestamp.toDate());
      }
    }

    List productos = widget.pedidoData['productos'] ?? [];
    Color colorActual = _obtenerColorEstado(_estadoActual);

    return Scaffold(
      backgroundColor: fondoGrisClaro,
      appBar: AppBar(
        title: const Text("Comprobante de Pedido", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.3)),
        backgroundColor: vinoColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ================= CONTENEDOR TIPO TICKET DIGITAL =================
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 6))
                ],
              ),
              padding: const EdgeInsets.all(22.0),
              child: Column(
                children: [
                  Text(
                    widget.pedidoData['nombreAlumno'] ?? 'Alumno',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: 0.2),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: fondoGrisClaro, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      "Código: ${widget.pedidoData['idPedido'] ?? 'N/A'}",
                      style: TextStyle(color: Colors.grey[700], fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Código QR moderno
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: fondoGrisClaro, width: 2),
                    ),
                    child: QrImageView(
                      data: widget.pedidoData['idPedido'] ?? 'ID_FALSO',
                      version: QrVersions.auto,
                      size: 180.0,
                      gapless: false,
                      eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: vinoColor),
                      dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: vinoColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text(
                      "Muestra este código en el cafetín para recoger tu pedido rápido",
                      style: TextStyle(fontSize: 11, color: Colors.grey[500], height: 1.3),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Info de Estado Metódico
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("FECHA Y HORA", style: TextStyle(color: Colors.grey[400], fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text(fechaFormateada, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorActual.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: _actualizando
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(
                          _estadoActual.toUpperCase(),
                          style: TextStyle(
                              color: colorActual == amarilloColor ? const Color(0xFF8A6D00) : colorActual,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.5
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    child: Divider(color: Colors.grey.withOpacity(0.15), thickness: 1),
                  ),

                  // Lista de Productos
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                        "DETALLE DE PRODUCTOS",
                        style: TextStyle(color: vinoColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)
                    ),
                  ),
                  const SizedBox(height: 10),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: productos.length,
                    itemBuilder: (context, idx) {
                      var item = productos[idx];
                      num itemPrecio = item['precio'] ?? 0;
                      num itemCantidad = item['cantidad'] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${item['nombre']}  x$itemCantidad",
                              style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "S/ ${(itemPrecio * itemCantidad).toStringAsFixed(2)}",
                              style: TextStyle(fontSize: 13, color: Colors.grey[700], fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(color: Colors.grey.withOpacity(0.15), thickness: 1),
                  ),

                  // Total de la Operación
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Pagado", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                      Text(
                        "S/ ${(widget.pedidoData['totalPagado'] ?? 0.0).toStringAsFixed(2)}",
                        style: TextStyle(color: vinoColor, fontWeight: FontWeight.w800, fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ================= CONTROLADOR DE ESTADOS (SOLO VISIBLE SI ES ADMIN) =================
            if (widget.esAdmin) ...[
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Text(
                      "Cambiar estado del pedido (Admin)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8.0,
                runSpacing: 10.0,
                alignment: WrapAlignment.center,
                children: [
                  _buildBotonEstado("pendiente", "Pendiente"),
                  _buildBotonEstado("recibido", "Recibido"),
                  _buildBotonEstado("preparado", "Preparado"),
                  _buildBotonEstado("recoger", "Por Recoger"),
                  _buildBotonEstado("entregado", "Entregado"),
                ],
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonEstado(String claveEstado, String textoVisual) {
    bool esElActivo = _estadoActual == claveEstado;
    Color colorBase = _obtenerColorEstado(claveEstado);

    return InkWell(
      onTap: _actualizando ? null : () => _actualizarEstadoPedido(claveEstado),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: esElActivo ? colorBase : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: esElActivo ? Colors.transparent : colorBase.withOpacity(0.4),
              width: 1.2
          ),
          boxShadow: esElActivo ? [
            BoxShadow(color: colorBase.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))
          ] : null,
        ),
        child: Text(
          textoVisual,
          style: TextStyle(
            color: esElActivo
                ? (colorBase == amarilloColor ? Colors.black87 : Colors.white)
                : (colorBase == amarilloColor ? const Color(0xFF8A6D00) : colorBase),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}