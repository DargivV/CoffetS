import 'dart:convert';
import 'package:coffets/controller/gestion_producto_controller.dart';
import 'package:flutter/material.dart';

class GestionProductoView extends StatefulWidget {
  final String? productoId;
  final Map<String, dynamic>? datos;

  const GestionProductoView({Key? key, this.productoId, this.datos}) : super(key: key);

  @override
  State<GestionProductoView> createState() => _GestionProductoViewState();
}

class _GestionProductoViewState extends State<GestionProductoView> {
  final _formKey = GlobalKey<FormState>();
  final GestionProductoController _controller = GestionProductoController();

  bool _isLoading = false;

  late TextEditingController _nombreCtrl;
  late TextEditingController _precioCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _kcalCtrl;

  String _imagenBase64 = '';
  String? _categoriaSeleccionada;

  final List<String> _categorias = [
    'Desayunos',
    'Almuerzos',
    'Bebidas',
    'Snacks',
    'Promociones'
  ];

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);

  bool get esModoEditar => widget.productoId != null;

  @override
  void initState() {
    super.initState();

    if (esModoEditar) {
      _nombreCtrl = TextEditingController(text: widget.datos?['nombre'] ?? '');
      _precioCtrl = TextEditingController(text: widget.datos?['precio']?.toString() ?? '');
      _stockCtrl = TextEditingController(text: widget.datos?['stock']?.toString() ?? '');
      _kcalCtrl = TextEditingController(text: widget.datos?['kcal']?.toString() ?? '');
      _imagenBase64 = widget.datos?['imagenBase64'] ?? '';

      String? catFirebase = widget.datos?['categoria'];
      if (_categorias.contains(catFirebase)) {
        _categoriaSeleccionada = catFirebase;
      }
    } else {
      _nombreCtrl = TextEditingController();
      _precioCtrl = TextEditingController();
      _stockCtrl = TextEditingController();
      _kcalCtrl = TextEditingController();
      _imagenBase64 = '';
      _categoriaSeleccionada = _categorias.first;
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _kcalCtrl.dispose();
    super.dispose();
  }

  Future<void> _procesarSeleccionImagen() async {
    try {
      String? base64Result = await _controller.pickImageAsBase64();
      if (base64Result != null) {
        setState(() {
          _imagenBase64 = base64Result;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar imagen: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Widget _dibujarPrevisualizacionImagen() {
    if (_imagenBase64.isEmpty) {
      return Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey[300]!, width: 2, style: BorderStyle.solid)
        ),
        child: Image.asset('assets/images/add_food_placeholder.png', fit: BoxFit.cover, errorBuilder: (c, e, s) {
          return const Icon(Icons.add_a_photo_rounded, size: 42, color: Colors.grey);
        }),
      );
    }
    try {
      return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))
            ]
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.memory(
            base64Decode(_imagenBase64),
            width: 140,
            height: 140,
            fit: BoxFit.cover,
          ),
        ),
      );
    } catch (e) {
      return Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(24)),
        child: const Icon(Icons.broken_image_rounded, size: 42, color: Colors.red),
      );
    }
  }

  void _guardarFormulario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _controller.guardarProducto(
        productoId: widget.productoId,
        nombre: _nombreCtrl.text.trim(),
        precio: double.parse(_precioCtrl.text.trim()),
        stock: int.parse(_stockCtrl.text.trim()),
        kcal: int.parse(_kcalCtrl.text.trim().isEmpty ? '0' : _kcalCtrl.text.trim()),
        categoria: _categoriaSeleccionada!,
        imagenBase64: _imagenBase64,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(esModoEditar ? "✨ Cambios guardados con éxito" : "🚀 Producto incorporado al menú"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al procesar: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
            esModoEditar ? "Editar Detalles del Menú" : "Añadir Nuevo Platillo",
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
        ),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // ================= FOTO DEL PRODUCTO SELECCIONABLE =================
              GestureDetector(
                onTap: _procesarSeleccionImagen,
                child: Column(
                  children: [
                    _dibujarPrevisualizacionImagen(),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: vinoColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _imagenBase64.isEmpty ? "Subir fotografía" : "Reemplazar fotografía",
                        style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // CAMPOS DELPRDUICTO
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey[200]!)
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      //  Nombre
                      TextFormField(
                        controller: _nombreCtrl,
                        decoration: InputDecoration(
                          labelText: "Nombre del Producto",
                          prefixIcon: Icon(Icons.fastfood_rounded, color: vinoColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) => val!.trim().isEmpty ? "Por favor, ingresa el nombre" : null,
                      ),
                      const SizedBox(height: 16),

                      // ComboBox Categorías
                      DropdownButtonFormField<String>(
                        value: _categoriaSeleccionada,
                        decoration: InputDecoration(
                          labelText: "Categoría en Vitrina",
                          prefixIcon: Icon(Icons.category_rounded, color: vinoColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _categorias.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _categoriaSeleccionada = newValue;
                          });
                        },
                        validator: (val) => val == null ? "Selecciona una categoría" : null,
                      ),
                      const SizedBox(height: 16),

                      // Fila: Precio e Inventario
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _precioCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: "Precio",
                                prefixText: "S/ ",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (val) => double.tryParse(val ?? '') == null ? "Requerido" : null,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: _stockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Stock",
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (val) => int.tryParse(val ?? '') == null ? "Requerido" : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      //
                      TextFormField(
                        controller: _kcalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Aporte Calórico (kcal)",
                          prefixIcon: Icon(Icons.local_fire_department_rounded, color: vinoColor),
                          suffixText: "kcal",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) {
                          if (val!.trim().isNotEmpty && int.tryParse(val) == null) {
                            return "Ingresa un número entero";
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // BOTTON DOBLE dependiendoen modo crear o editar ps
              ElevatedButton(
                onPressed: _guardarFormulario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: vinoColor,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: Text(
                  esModoEditar ? "GUARDAR ACTUALIZACIÓN" : "PUBLICAR EN CATÁLOGO",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}