import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coffets/models/ProductoModel.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CarritoController {
  // Patrón Singleton para acceder al carrito desde cualquier vista
  static final CarritoController _instance = CarritoController._internal();
  factory CarritoController() => _instance;
  CarritoController._internal();

  // El mapa almacena: ID_del_producto -> { 'producto': ProductoModel, 'cantidad': int }
  final Map<String, Map<String, dynamic>> _items = {};

  Map<String, Map<String, dynamic>> get items => _items;

  void agregarProducto(ProductoModel producto) {
    if (_items.containsKey(producto.idProducto)) {
      _items[producto.idProducto]!['cantidad']++;
    } else {
      _items[producto.idProducto] = {
        'producto': producto,
        'cantidad': 1,
      };
    }
  }

  void reducirCantidad(String idProducto) {
    if (!_items.containsKey(idProducto)) return;
    if (_items[idProducto]!['cantidad'] > 1) {
      _items[idProducto]!['cantidad']--;
    } else {
      _items.remove(idProducto);
    }
  }

  void eliminarItem(String idProducto) {
    _items.remove(idProducto);
  }

  void vaciarCarrito() {
    _items.clear();
  }

  double get subtotal => _items.values.fold(0.0, (suma, item) {
    final ProductoModel p = item['producto'];
    final int cant = item['cantidad'];
    return suma + (p.precio * cant);
  });

  double get total => subtotal; // Puedes sumarle costo de entrega si lo requieres

  // ================= LÓGICA DE COMPRA / HACER PEDIDO =================
  Future<void> procesarPedido({
    required String metodoPago,
    String comprobanteBase64 = "",
    required Function(String) onError,
    required Function(String) onSuccess // <--- Ahora recibe el ID String
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return onError("Sesión no válida");
    if (_items.isEmpty) return onError("El carrito está vacío");

    final firestore = FirebaseFirestore.instance;
    final userRef = firestore.collection('usuarios').doc(user.uid);
    final pedidoRef = firestore.collection('pedidos').doc(); // Generamos el ID aquí

    try {
      await firestore.runTransaction((transaction) async {
        DocumentSnapshot userSnapshot = await transaction.get(userRef);
        if (!userSnapshot.exists) throw Exception("Usuario no encontrado");

        double saldoActual = (userSnapshot.get('saldoMonedas') ?? 0.0).toDouble();
        String nombreAlumno = "${userSnapshot.get('nombre')} ${userSnapshot.get('apellido')}";
        String codigoAlumno = userSnapshot.get('codigoAlumno') ?? '';

        if (metodoPago == "saldo") {
          if (saldoActual < total) {
            throw Exception("Saldo insuficiente. ¡Recarga tus monedas!");
          }
          transaction.update(userRef, {'saldoMonedas': saldoActual - total});
        }

        List<Map<String, dynamic>> listaProductosJson = _items.values.map((item) {
          final ProductoModel p = item['producto'];
          return {
            'idProducto': p.idProducto,
            'nombre': p.nombre,
            'cantidad': item['cantidad'],
            'precio': p.precio,
          };
        }).toList();

        transaction.set(pedidoRef, {
          'idPedido': pedidoRef.id,
          'idAlumno': user.uid,
          'nombreAlumno': nombreAlumno,
          'codigoAlumno': codigoAlumno,
          'fecha': FieldValue.serverTimestamp(),
          'totalPagado': total,
          'metodoPago': metodoPago,
          'comprobantePago': comprobanteBase64,
          'estado': metodoPago == "saldo" ? "recibido" : "pendiente",
          'productos': listaProductosJson,
        });
      });

      // ÉXITO: Limpiamos y devolvemos el ID
      vaciarCarrito();
      onSuccess(pedidoRef.id); // <--- Aquí pasamos el ID que generamos antes de la transacción

    } catch (e) {
      onError(e.toString().replaceAll("Exception:", ""));
    }
  }
}