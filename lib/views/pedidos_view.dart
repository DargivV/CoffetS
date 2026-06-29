import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'pedido_detalle_view.dart';

class PedidosView extends StatelessWidget {
  const PedidosView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";
    final Color vinoColor = const Color(0xFF5A001C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Mis Pedidos", style: TextStyle(color: Colors.white)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pedidos')
            .where('idAlumno', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Aún no has realizado ningún pedido."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var pedido = doc.data() as Map<String, dynamic>;
              String estado = pedido['estado'] ?? 'pendiente';

              Color estadoColor = Colors.orange;
              if (estado == 'recibido') estadoColor = Colors.blue;
              if (estado == 'listo') estadoColor = Colors.green;
              if (estado == 'entregado') estadoColor = Colors.grey;

              return Card(
                margin: const EdgeInsets.only(bottom:12),
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: estadoColor.withOpacity(0.1),
                    child: Icon(Icons.fastfood, color: estadoColor),
                  ),
                  title: Text("Pedido #${doc.id.substring(0, 5).toUpperCase()}"),
                  subtitle: Text("Total: S/ ${(pedido['totalPagado'] ?? 0.0).toStringAsFixed(2)}"),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: estadoColor, borderRadius: BorderRadius.circular(8)),
                    child: Text(estado.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  onTap: () {
                    // Al hacer clic, abre la vista de detalle mandándole los datos completos
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => PedidoDetalleView(pedidoData: pedido)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}