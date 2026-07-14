import 'package:coffets/controller/catalogo_home_admin_controller.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'gestion_producto_view.dart';

class CatalogoHomeAdminView extends StatefulWidget {
  const CatalogoHomeAdminView({Key? key}) : super(key: key);

  @override
  State<CatalogoHomeAdminView> createState() => _CatalogoHomeAdminViewState();
}

class _CatalogoHomeAdminViewState extends State<CatalogoHomeAdminView> {
  final CatalogoHomeAdminController _controller = CatalogoHomeAdminController();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? "";

  String _categoriaSeleccionada = "Todos";
  final TextEditingController _searchController = TextEditingController();
  String _busquedaTexto = "";

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);
  final Color fondoGrisClaro = const Color(0xFFF5F7F9);

  final List<String> _categorias = [
    'Todos',
    'Desayunos',
    'Almuerzos',
    'Bebidas',
    'Snacks',
    'Promociones'
  ];
 //buscar
  void _buscarYCambiarCategoria(String texto) async {
    if (texto.isEmpty) return;
    if (_categoriaSeleccionada == 'Todos') return;

    String queryText = texto.toLowerCase();

    try {
      final snapshot = await FirebaseFirestore.instance.collection('catalogo').get();

      for (var doc in snapshot.docs) {
        var data = doc.data();
        String nombreProducto = (data['nombre'] ?? '').toString().toLowerCase();

        if (nombreProducto.contains(queryText)) {
          String categoriaProducto = data['categoria'] ?? '';

          if (_categorias.contains(categoriaProducto) && _categoriaSeleccionada != categoriaProducto) {
            setState(() {
              _categoriaSeleccionada = categoriaProducto;
            });
            break;
          }
        }
      }
    } catch (e) {
      debugPrint("Error en la búsqueda interactiva: $e");
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondoGrisClaro,
      body: SafeArea(
        child: Column(
          children: [
            // TITULASO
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

                  if (snapshot.hasData && snapshot.data!.exists) {
                    var data = snapshot.data!.data() as Map<String, dynamic>;
                    nombreAlumno = "${data['nombre'] ?? ''} ${data['apellido'] ?? ''}";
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
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: 0.5),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            Text("¡Hola, Admin! $nombreAlumno 👋", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text("Panel Administrador • Gestionar catálogo", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  );
                },
              ),
            ),


            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _busquedaTexto = value;
                  });
                  _buscarYCambiarCategoria(value);
                },
                decoration: InputDecoration(
                  hintText: "Buscar producto para gestionar...",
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

            // CATEGORIAS
            Container(
              padding: const EdgeInsets.only(bottom: 12),
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categorias.length,
                itemBuilder: (context, index) {
                  final cat = _categorias[index];
                  bool esSelec = _categoriaSeleccionada == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                            color: esSelec ? vinoColor : Colors.grey[700],
                            fontWeight: esSelec ? FontWeight.w800 : FontWeight.w500,
                            fontSize: 13
                        ),
                      ),
                      selected: esSelec,
                      selectedColor: amarilloColor,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: esSelec ? amarilloColor : Colors.grey.withOpacity(0.15),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: esSelec ? 1 : 0,
                      onSelected: (bool selected) {
                        if (selected) {
                          _searchController.clear();
                          setState(() {
                            _categoriaSeleccionada = cat;
                            _busquedaTexto = "";
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            // ENLISUTAR PRODUCTOS
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _categoriaSeleccionada == 'Todos'
                    ? FirebaseFirestore.instance.collection('catalogo').snapshots()
                    : _controller.obtenerProductosPorCategoria(_categoriaSeleccionada),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: vinoColor));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.layers_clear_rounded, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            "No hay productos en '$_categoriaSeleccionada'",
                            style: const TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }

                  // Obtenemos los documentos
                  List<QueryDocumentSnapshot> docs = snapshot.data!.docs;


                  if (_busquedaTexto.isNotEmpty) {
                    docs = docs.toList();
                    docs.sort((a, b) {
                      var dataA = a.data() as Map<String, dynamic>;
                      var dataB = b.data() as Map<String, dynamic>;
                      bool aCoincide = (dataA['nombre'] ?? '').toString().toLowerCase().contains(_busquedaTexto.toLowerCase());
                      bool bCoincide = (dataB['nombre'] ?? '').toString().toLowerCase().contains(_busquedaTexto.toLowerCase());
                      if (aCoincide && !bCoincide) return -1;
                      if (!aCoincide && bCoincide) return 1;
                      return 0;
                    });
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.76,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var doc = docs[index];
                      var prod = doc.data() as Map<String, dynamic>;

                      String nombre = prod['nombre'] ?? 'Producto';
                      double precio = (prod['precio'] ?? 0.0).toDouble();
                      int stock = prod['stock'] ?? 0;
                      String? imgBase64 = prod['imagenBase64'];

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Contenedor de la Imagen
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _controller.obtenerImagenProducto(imgBase64),
                                ),
                              ),
                              // Detalles del Producto
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "S/ ${precio.toStringAsFixed(2)}",
                                      style: TextStyle(
                                        color: vinoColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Stock: $stock",
                                          style: TextStyle(
                                            color: stock > 0 ? Colors.grey[600] : Colors.red,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        // Boton EDITAR
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => GestionProductoView(
                                                  productoId: doc.id,
                                                  datos: prod,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.green[50],
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.edit_rounded,
                                              color: Colors.green,
                                              size: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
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

      // floating pa ventna flotante
      floatingActionButton: FloatingActionButton(
        backgroundColor: amarilloColor,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Icon(Icons.add, color: vinoColor, size: 28),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const GestionProductoView()),
          );
        },
      ),
    );
  }
}