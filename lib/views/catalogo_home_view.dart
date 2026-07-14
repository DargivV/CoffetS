import 'dart:convert';
import 'package:coffets/controller/carrito_controller.dart';
import 'package:coffets/models/ProductoModel.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CatalogoHomeView extends StatefulWidget {
  const CatalogoHomeView({Key? key}) : super(key: key);

  @override
  State<CatalogoHomeView> createState() => _CatalogoHomeViewState();
}

class _CatalogoHomeViewState extends State<CatalogoHomeView> {
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? "";
  String _categoriaSeleccionada = "Todos";

  // Controlador para el campo de texto de búsqueda
  final TextEditingController _searchController = TextEditingController();
  String _busquedaTexto = "";

  final Map<String, IconData> _iconosCategorias = {
    'Todos': Icons.grid_view_rounded,
    'Desayunos': Icons.breakfast_dining_rounded,
    'Almuerzos': Icons.lunch_dining_rounded,
    'Bebidas': Icons.local_cafe_rounded,
    'Snacks': Icons.cookie_rounded,
    'Promociones': Icons.local_offer_rounded,
  };

  // Método para buscar el producto globalmente en Firestore y cambiar de sección
  void _buscarYCambiarCategoria(String texto) async {
    if (texto.isEmpty) return;
    if (_categoriaSeleccionada == 'Todos') return;

    // Convertimos a minúsculas para una búsqueda más flexible
    String queryText = texto.toLowerCase();

    try {
      // Buscamos en todo el catálogo de Firebase
      final snapshot = await FirebaseFirestore.instance.collection('catalogo').get();

      for (var doc in snapshot.docs) {
        var data = doc.data();
        String nombreProducto = (data['nombre'] ?? '').toString().toLowerCase();

        // Si el nombre del producto contiene lo que escribió el usuario
        if (nombreProducto.contains(queryText)) {
          String categoriaProducto = data['categoria'] ?? '';

          // Verificamos que la categoría exista en nuestra lista válida
          if (_iconosCategorias.containsKey(categoriaProducto) && _categoriaSeleccionada != categoriaProducto) {
            setState(() {
              _categoriaSeleccionada = categoriaProducto;
            });
            break; // Salimos del bucle una vez encontrada la primera coincidencia
          }
        }
      }
    } catch (e) {
      debugPrint("Error en la búsqueda interactiva: $e");
    }
  }

  Widget _obtenerImagen(String base64Str) {
    if (base64Str.isEmpty) {
      return Container(
        color: Colors.grey[100],
        child: const Icon(Icons.fastfood_rounded, size: 45, color: Colors.grey),
      );
    }
    try {
      return Image.memory(base64Decode(base64Str), fit: BoxFit.cover);
    } catch (e) {
      return Container(
        color: Colors.grey[100],
        child: const Icon(Icons.broken_image_rounded, color: Colors.grey),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);
    final Color amarilloColor = const Color(0xFFFFCC00);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER SUPERIOR =================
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
                  String nombreAlumno = "Cargando...";
                  double saldo = 0.0;

                  if (snapshot.hasData && snapshot.data!.exists) {
                    var data = snapshot.data!.data() as Map<String, dynamic>;
                    nombreAlumno = "${data['nombre'] ?? ''} ${data['apellido'] ?? ''}";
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
                            Text("¡Hola, $nombreAlumno! 👋", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text("Que tengas un excelente día", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tarjeta de Saldo Disponible
                      Container(
                        width: 145,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))
                            ]
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 12.0, left: 10, right: 10),
                              child: Column(
                                children: [
                                  const Text("SALDO DISPONIBLE", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                  const SizedBox(height: 2),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text("S/ ${saldo.toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontSize: 26, fontWeight: FontWeight.w800)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(left: 6.0, right: 6.0, bottom: 6.0),
                              child: SizedBox(
                                width: double.infinity,
                                height: 32,
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.pushNamed(context, '/saldo'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: amarilloColor,
                                    elevation: 0,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: Icon(Icons.add_circle_outline_rounded, size: 14, color: vinoColor),
                                  label: Text("Recargar", style: TextStyle(color: vinoColor, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            )
                          ],
                        ),
                      )
                    ],
                  );
                },
              ),
            ),

            // ================= BARRA DE BÚSQUEDA INTELIGENTE =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _busquedaTexto = value;
                  });
                  // Dispara el detector para saltar de categoría si encuentra el producto
                  _buscarYCambiarCategoria(value);
                },
                decoration: InputDecoration(
                  hintText: "Buscar un antojo...",
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: vinoColor),
                  suffixIcon: _busquedaTexto.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      setState(() { _busquedaTexto = ""; });
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.withOpacity(0.1))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: vinoColor.withOpacity(0.3))),
                ),
              ),
            ),

            // ================= LISTA HORIZONTAL DE CATEGORÍAS =================
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ['Todos','Desayunos', 'Almuerzos', 'Bebidas', 'Snacks', 'Promociones'].map((cat) {
                  bool esSelec = _categoriaSeleccionada == cat;
                  IconData? icono = _iconosCategorias[cat] ?? Icons.fastfood_rounded;

                  return Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: GestureDetector(
                      onTap: () {
                        _searchController.clear(); // Limpia la búsqueda al cambiar manualmente
                        setState(() {
                          _categoriaSeleccionada = cat;
                          _busquedaTexto = "";
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: esSelec ? vinoColor : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: esSelec ? Colors.transparent : Colors.grey.withOpacity(0.2)),
                          boxShadow: esSelec ? [BoxShadow(color: vinoColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))] : [],
                        ),
                        child: Row(
                          children: [
                            Icon(icono, size: 18, color: esSelec ? amarilloColor : Colors.grey[700]),
                            const SizedBox(width: 6),
                            Text(cat, style: TextStyle(color: esSelec ? Colors.white : Colors.black87, fontWeight: esSelec ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // ================= LISTADO DINÁMICO DE PRODUCTOS (CON FILTRADO PRIMARIO) =================
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _categoriaSeleccionada == 'Todos'
                    ? FirebaseFirestore.instance.collection('catalogo').snapshots()
                    : FirebaseFirestore.instance
                    .collection('catalogo')
                    .where('categoria', isEqualTo: _categoriaSeleccionada)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: vinoColor));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No hay productos.", style: TextStyle(color: Colors.grey)));
                  }

                  // Mapeamos los productos
                  List<ProductoModel> productos = snapshot.data!.docs
                      .map((doc) => ProductoModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
                      .toList();

                  // Filtramos y ordenamos la lista localmente para poner los que coinciden al principio
                  if (_busquedaTexto.isNotEmpty) {
                    productos.sort((a, b) {
                      bool aCoincide = a.nombre.toLowerCase().contains(_busquedaTexto.toLowerCase());
                      bool bCoincide = b.nombre.toLowerCase().contains(_busquedaTexto.toLowerCase());
                      if (aCoincide && !bCoincide) return -1;
                      if (!aCoincide && bCoincide) return 1;
                      return 0;
                    });
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: productos.length,
                    itemBuilder: (context, index) {
                      final prod = productos[index];
                      bool tieneStock = prod.stock > 0;

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                      child: _obtenerImagen(prod.imagenBase64),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: FloatingActionButton.small(
                                      heroTag: "btn_${prod.nombre}_$index",
                                      backgroundColor: tieneStock ? vinoColor : Colors.grey,
                                      elevation: 2,
                                      onPressed: tieneStock ? () {
                                        CarritoController().agregarProducto(prod);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text("¡${prod.nombre} añadido al carrito! 🛒"),
                                            duration: const Duration(seconds: 1),
                                            backgroundColor: vinoColor,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                        );
                                      } : null,
                                      child: Icon(Icons.add_shopping_cart_rounded, size: 18, color: tieneStock ? amarilloColor : Colors.white70),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(prod.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("S/ ${prod.precio.toStringAsFixed(2)}", style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 15)),
                                      Text("🔥 ${prod.kcal} kcal", style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.circle, size: 8, color: tieneStock ? Colors.green : Colors.red),
                                      const SizedBox(width: 4),
                                      Text(
                                          tieneStock ? "Stock: ${prod.stock}" : "Agotado",
                                          style: TextStyle(color: tieneStock ? Colors.green[700] : Colors.red, fontSize: 11, fontWeight: FontWeight.w500)
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          ],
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
}