import 'dart:convert';
import 'package:coffets/views/adminviews/RecargaDetalleAdminView.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PedidosAdminView extends StatelessWidget {
  const PedidosAdminView({super.key});


  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);
    final Color amarilloColor = const Color(0xFFFFCC00);

    return DefaultTabController(
      length: 2, // 2 Pestañas: Pedidos y Recargas
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F9), // Fondo gris claro consistente
        appBar: AppBar(
          title: const Text(
              "Aprobaciones Pendientes",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)
          ),
          backgroundColor: vinoColor,
          automaticallyImplyLeading: false,
          centerTitle: true,
          bottom: TabBar(
            indicatorColor: amarilloColor,
            labelColor: amarilloColor,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
            tabs: const [
              Tab(icon: Icon(Icons.qr_code_scanner), text: "Pedidos"),
              Tab(icon: Icon(Icons.account_balance_wallet_outlined), text: "Recargas"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // PESTAÑA 1: PEDIDOS PENDIENTES
            RefreshIndicator(
              onRefresh: () async {}, // Funcionalidad nativa de arrastrar para refrescar
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSeccionTitulo(Icons.receipt_long_rounded, "Validación de pedidos", Colors.purple),
                    const SizedBox(height: 12),
                    _buildStreamPedidos(),
                  ],
                ),
              ),
            ),

            // PESTAÑA 2: RECARGAS PENDIENTES
            RefreshIndicator(
              onRefresh: () async {},
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSeccionTitulo(Icons.account_balance_wallet_rounded, "Validación de Recargas", Colors.blue),
                    const SizedBox(height: 12),
                    _buildStreamRecargas(vinoColor),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionTitulo(IconData icono, String titulo, Color colorIcono) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: colorIcono.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icono, color: colorIcono, size: 20),
        ),
        const SizedBox(width: 10),
        Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black87)),
      ],
    );
  }

  // 1. STREAM DE PEDIDOS YAPES/PLIN PENDIENTES
  Widget _buildStreamPedidos() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pedidos')
          .where('estado', isEqualTo: 'pendiente')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyContainer("No hay pedidos por verificar.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var pedido = doc.data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 3))]
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text(pedido['nombreAlumno'] ?? 'Alumno sin nombre', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                subtitle: Text("Método: ${pedido['metodoPago'].toString().toUpperCase()}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        "S/ ${(pedido['totalPagado'] ?? 0.0).toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF5A001C))
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PedidoDetalleAdminView(pedidoId: doc.id, data: pedido),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // 2. STREAM DE TICKETS DE RECARGA PENDIENTES
  Widget _buildStreamRecargas(Color vinoColor) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tickets_recarga')
          .where('estado', isEqualTo: 'pendiente')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyContainer("No hay solicitudes de recarga pendientes.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var ticket = doc.data() as Map<String, dynamic>;

            return TarjetaRecargaItem(
              ticketId: doc.id,
              ticketData: ticket,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyContainer(String texto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.assignment_turned_in_rounded, size: 40, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(texto, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class PedidoDetalleAdminView extends StatelessWidget {
  final String pedidoId;
  final Map<String, dynamic> data;

  const PedidoDetalleAdminView({super.key, required this.pedidoId, required this.data});

  Widget _renderizarBoucher(String base64Str) {
    if (base64Str.isEmpty || base64Str.length < 50) {
      return Container(
        height: 180,
        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(16)),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_not_supported_rounded, size: 40, color: Colors.grey),
              SizedBox(height: 6),
              Text("Captura no válida o inexistente", style: TextStyle(color: Colors.grey, fontSize: 12))
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.memory(base64Decode(base64Str), height: 320, fit: BoxFit.contain),
    );
  }

  void _resolverPedido(BuildContext context, String nuevoEstado, String mensaje) async {
    await FirebaseFirestore.instance.collection('pedidos').doc(pedidoId).update({
      'estado': nuevoEstado,
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: nuevoEstado == 'recibido' ? Colors.green : Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);
    final List productos = data['productos'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text("Validación de Pedido", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 15),
                  Text(data['nombreAlumno'] ?? 'Alumno', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(6)),

                    child: Text("ID: $pedidoId", style: const TextStyle(fontSize: 15, color: Colors.grey, fontWeight: FontWeight.w800)),
                  ),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                  const Text("PRODUCTOS:", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 6),
                  ...productos.map((p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: Text("• ${p['nombre']} (x${p['cantidad']})", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  )),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Operación:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text("S/ ${(data['totalPagado'] ?? 0.0).toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontSize: 18, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text("Comprobante Adjunto:", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 8),
            Center(child: _renderizarBoucher(data['comprobantePago'] ?? '')),
            const SizedBox(height: 24),

            // FILA DE ACCIONES DUALES (APROBAR / RECHAZAR)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _resolverPedido(context, 'rechazado', "❌ Pedido denegado/rechazado"),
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
                    onPressed: () => _resolverPedido(context, 'recibido', "✔ Pedido enviado a preparación"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text("Aprobar", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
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


class TarjetaRecargaItem extends StatelessWidget {
  final String ticketId;
  final Map<String, dynamic> ticketData;

  const TarjetaRecargaItem({
    Key? key,
    required this.ticketId,
    required this.ticketData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String idAlumno = ticketData['idAlumno'] ?? '';

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('usuarios').doc(idAlumno).get(),
      builder: (context, userSnapshot) {
        String nombreMostrar = "Cargando alumno...";

        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          var userData = userSnapshot.data!.data() as Map<String, dynamic>;
          String nombre = userData['nombre'] ?? 'Alumno';
          String apellido = userData['apellido'] ?? '';
          nombreMostrar = "$nombre $apellido".trim();
        } else if (userSnapshot.connectionState == ConnectionState.done && !userSnapshot.data!.exists) {
          nombreMostrar = "Usuario no registrado";
        }

        // validar monto no null , sino se me rompe
        double montoRecarga = 0.0;
        if (ticketData['monto'] != null) {
          montoRecarga = (ticketData['monto'] as num).toDouble();
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 3))]
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading:  Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.15), shape: BoxShape.circle), // Opcional
              child: Icon(Icons.currency_exchange_rounded, color: Colors.orange, size: 22),
            ),
            title: Text(
              nombreMostrar,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            subtitle: Text("Método: ${ticketData['metodo'].toString().toUpperCase()}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    "S/ ${montoRecarga.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.green)
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
              ],
            ),
            onTap: () {
              Map<String, dynamic> datosCompletos = Map.from(ticketData);
              datosCompletos['nombre'] = nombreMostrar;
              datosCompletos['monto'] = montoRecarga; // inyectar el valor mapeado seguro

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecargaDetalleAdminView(
                    ticketId: ticketId,
                    data: datosCompletos,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}