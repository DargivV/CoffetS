
class ProductoModel {
  String idProducto;
  String nombre;
  String codigoProducto;
  String categoria;
  int kcal;
  int stock;
  double precio;
  String imagenBase64;

  ProductoModel({
    required this.idProducto,
    required this.nombre,
    required this.codigoProducto,
    required this.categoria,
    required this.kcal,
    required this.stock,
    required this.precio,
    required this.imagenBase64,
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json, String id) {
    return ProductoModel(
      idProducto: id,
      nombre: json['nombre'] ?? '',
      codigoProducto: json['codigoProducto'] ?? '',
      categoria: json['categoria'] ?? 'Desayunos',
      kcal: json['kcal'] ?? 0,
      stock: json['stock'] ?? 0,
      precio: (json['precio'] ?? 0.0).toDouble(),
      imagenBase64: json['imagenBase64'] ?? '',
    );
  }
}