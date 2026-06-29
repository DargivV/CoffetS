import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
//aqui si n tengo idea como funcioan los graficos
class ReporteView extends StatefulWidget {
  const ReporteView({Key? key}) : super(key: key);

  @override
  State<ReporteView> createState() => _ReporteViewState();
}

class _ReporteViewState extends State<ReporteView> {
  String _filtroTiempo = "Día"; // Opciones: "Día", "Semana", "Año"

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);
  final Color fondoGrisClaro = const Color(0xFFF5F7F9);

  // CORREGIDO: Cambiado el tipo de retorno a Map<String, dynamic> para coincidir con la estructura real
  Map<String, dynamic> _obtenerEstiloEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return {
          'color': const Color(0xFFFFCC00), // Amarillo
          'texto': 'Pendiente',
          'textColor': Colors.black87
        };
      case 'pago recibido':
      case 'recibido':
        return {
          'color': Colors.red[700]!, // Rojo
          'texto': 'Pago Recibido',
          'textColor': Colors.white
        };
      case 'preparando':
        return {
          'color': Colors.orange[700]!, // Naranja / Preparado
          'texto': 'Preparando',
          'textColor': Colors.white
        };
      case 'listo para recoger':
      case 'listo':
        return {
          'color': Colors.green[600]!, // Verde
          'texto': 'Listo para recoger',
          'textColor': Colors.white
        };
      case 'entregado':
        return {
          'color': Colors.black87, // Negro
          'texto': 'Entregado',
          'textColor': Colors.white
        };
      default:
        return {
          'color': Colors.grey[600]!,
          'texto': estado,
          'textColor': Colors.white
        };
    }
  }

  // Cambia de forma directa el estado del pedido en la nube
  void _actualizarEstadoPedido(String pedidoId, String nuevoEstado) async {
    try {
      await FirebaseFirestore.instance.collection('pedidos').doc(pedidoId).update({
        'estado': nuevoEstado,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Estado actualizado a: $nuevoEstado"),
            backgroundColor: vinoColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al cambiar estado: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // 2 Paneles: Estadísticas de Ventas y Gestión de Flujos
      child: Scaffold(
        backgroundColor: fondoGrisClaro,
        appBar: AppBar(
          title: const Text(
              "Reporte de Ventas",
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
              Tab(icon: Icon(Icons.analytics_rounded), text: "Estadísticas"),
              Tab(icon: Icon(Icons.assignment_turned_in_rounded), text: "Estados de Pedido"),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('pedidos')
              .orderBy('fecha', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            double ventasTotales = 0.0;
            int cantidadPedidos = 0;
            Map<String, int> conteoProductos = {};
            List<double> datosGraficoReal = [];
            DateTime ahora = DateTime.now();

            if (_filtroTiempo == "Día") {
              datosGraficoReal = [0.0, 0.0, 0.0];
            } else if (_filtroTiempo == "Semana") {
              datosGraficoReal = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
            } else {
              datosGraficoReal = List.generate(12, (index) => 0.0);
            }

            for (var doc in snapshot.data!.docs) {
              var pedido = doc.data() as Map<String, dynamic>;
              double totalPedido = (pedido['totalPagado'] ?? 0.0).toDouble();

              ventasTotales += totalPedido;
              cantidadPedidos++;

              Timestamp? timestamp = pedido['fecha'] as Timestamp?;
              if (timestamp != null) {
                DateTime fechaPedido = timestamp.toDate();

                if (_filtroTiempo == "Día" && fechaPedido.day == ahora.day && fechaPedido.month == ahora.month && fechaPedido.year == ahora.year) {
                  int hora = fechaPedido.hour;
                  if (hora >= 6 && hora < 12) datosGraficoReal[0] += totalPedido;
                  if (hora >= 12 && hora < 18) datosGraficoReal[1] += totalPedido;
                  if (hora >= 18 && hora < 24) datosGraficoReal[2] += totalPedido;
                } else if (_filtroTiempo == "Semana" && fechaPedido.isAfter(ahora.subtract(Duration(days: ahora.weekday)))) {
                  int indiceDia = fechaPedido.weekday - 1;
                  if (indiceDia >= 0 && indiceDia < 7) {
                    datosGraficoReal[indiceDia] += totalPedido;
                  }
                } else if (_filtroTiempo == "Año" && fechaPedido.year == ahora.year) {
                  int mesIndex = fechaPedido.month - 1;
                  if (mesIndex >= 0 && mesIndex < 12) {
                    datosGraficoReal[mesIndex] += totalPedido;
                  }
                }
              }

              List productos = pedido['productos'] ?? [];
              for (var p in productos) {
                String nombreProd = p['nombre'] ?? 'Desconocido';
                int cant = (p['cantidad'] ?? 0).toInt();
                conteoProductos[nombreProd] = (conteoProductos[nombreProd] ?? 0) + cant;
              }
            }

            String productoMasVendido = "Ninguno";
            int maxVendido = 0;
            conteoProductos.forEach((key, value) {
              if (value > maxVendido) {
                maxVendido = value;
                productoMasVendido = key;
              }
            });

            double barraMax = datosGraficoReal.isEmpty
                ? 0.0
                : datosGraficoReal.reduce((curr, next) => curr > next ? curr : next);

            return TabBarView(
              children: [
                // ================= PESTAÑA 1: KPI Y GRÁFICO =================
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Rango de consulta:", style: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey, fontSize: 13)),
                          DropdownButton<String>(
                            value: _filtroTiempo,
                            elevation: 2,
                            style: TextStyle(color: vinoColor, fontWeight: FontWeight.w800),
                            items: ["Día", "Semana", "Año"].map((String value) {
                              return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value == "Año" ? "Meses (Año)" : value)
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              setState(() {
                                _filtroTiempo = newValue!;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildKpiCard("Ventas Totales", "S/ ${ventasTotales.toStringAsFixed(2)}", Icons.monetization_on, Colors.green)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildKpiCard("Pedidos", "$cantidadPedidos und", Icons.shopping_bag, Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard("Producto Más Vendido", "$productoMasVendido ($maxVendido disp.)", Icons.star, Colors.amber, isFullWidth: true),
                      const SizedBox(height: 24),
                      const Text("Estadística de Ingresos", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black87)),
                      const SizedBox(height: 12),
                      Container(
                        height: 260,
                        padding: const EdgeInsets.only(top: 24, right: 16, left: 4, bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: barraMax > 0 ? barraMax + 20 : 50,
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 30,
                                  getTitlesWidget: (value, meta) {
                                    List<String> tags = [];
                                    if (_filtroTiempo == "Día") tags = ["Mañana", "Tarde", "Noche"];
                                    if (_filtroTiempo == "Semana") tags = ["Lun", "Mar", "Mie", "Jue", "Vie", "Sab", "Dom"];
                                    if (_filtroTiempo == "Año") tags = ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"];

                                    if (value.toInt() >= 0 && value.toInt() < tags.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                            tags[value.toInt()],
                                            style: TextStyle(fontSize: _filtroTiempo == "Año" ? 8 : 10, color: Colors.grey, fontWeight: FontWeight.bold)
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(show: true, drawVerticalLine: false),
                            borderData: FlBorderData(show: false),
                            barGroups: _generarDatosGrafico(datosGraficoReal, vinoColor, _filtroTiempo == "Año"),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ================= PESTAÑA 2: LISTADO Y CONTROL DE ESTADOS CORREGIDO =================
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    var pedido = doc.data() as Map<String, dynamic>;

                    String idPedido = doc.id;
                    String alumno = pedido['nombreAlumno'] ?? 'Alumno sin nombre';
                    String metodo = (pedido['metodoPago'] ?? 'N/A').toString().toUpperCase();
                    double total = (pedido['totalPagado'] ?? 0.0).toDouble();
                    String estadoActual = pedido['estado'] ?? 'pendiente';

                    // Extraemos el mapa plano de estilos de forma segura
                    var estilo = _obtenerEstiloEstado(estadoActual);

                    // ... dentro del itemBuilder del ListView.builder
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 3))]
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- AQUÍ ESTÁ LA INTEGRACIÓN DEL ID ---
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column( // Envolvemos en Column para poner el nombre arriba y el ID abajo
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          alumno,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.black87),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                          "ID: ${idPedido.substring(0, 8)}...", // Mostramos los primeros 8 caracteres
                                          style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.w600)
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: estilo['color'] as Color,
                                      borderRadius: BorderRadius.circular(12)
                                  ),
                                  child: Text(
                                      (estilo['texto'] as String).toUpperCase(),
                                      style: TextStyle(color: estilo['textColor'] as Color, fontWeight: FontWeight.w800, fontSize: 10)
                                  ),
                                )
                              ],
                            ),
                            // --- FIN DE LA INTEGRACIÓN ---

                            const SizedBox(height: 6),
                            // Detalles técnicos del pedido
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Método: $metodo", style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600)),
                                Text(
                                    "S/ ${total.toStringAsFixed(2)}",
                                    style: TextStyle(color: vinoColor, fontWeight: FontWeight.w800, fontSize: 15)
                                ),
                              ],
                            ),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, color: Color(0xFFEEEEEE))),

                            const SizedBox(height: 8),

                            const Text(
                              "Cambiar estado:",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),

                            const SizedBox(height: 8),

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildBotonCambio(
                                    'pendiente',
                                    'Pendiente',
                                    Colors.amber,
                                    Colors.black,
                                    idPedido,
                                    estadoActual,
                                  ),
                                  _buildBotonCambio(
                                    'recibido',
                                    'Pago recibido',
                                    Colors.red,
                                    Colors.white,
                                    idPedido,
                                    estadoActual,
                                  ),
                                  _buildBotonCambio(
                                    'preparando',
                                    'Preparando',
                                    Colors.orange,
                                    Colors.white,
                                    idPedido,
                                    estadoActual,
                                  ),
                                  _buildBotonCambio(
                                    'listo',
                                    'Listo',
                                    Colors.green,
                                    Colors.white,
                                    idPedido,
                                    estadoActual,
                                  ),
                                  _buildBotonCambio(
                                    'entregado',
                                    'Entregado',
                                    Colors.black87,
                                    Colors.white,
                                    idPedido,
                                    estadoActual,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper modular para construir los selectores rápidos de estado
  Widget _buildBotonCambio(String targetEstado, String etiqueta, Color colorFondo, Color colorTexto, String pedidoId, String estadoActual) {
    bool esActivo = estadoActual.toLowerCase() == targetEstado ||
        (targetEstado == 'recibido' && estadoActual.toLowerCase() == 'pago recibido') ||
        (targetEstado == 'listo' && estadoActual.toLowerCase() == 'listo para recoger');

    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: InkWell(
        onTap: () => _actualizarEstadoPedido(pedidoId, targetEstado),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: esActivo ? colorFondo : colorFondo.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colorFondo, width: 1.2)
          ),
          child: Text(
            etiqueta,
            style: TextStyle(
                color: esActivo ? colorTexto : colorFondo.withOpacity(0.9),
                fontSize: 11,
                fontWeight: FontWeight.w800
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(String titulo, String valor, IconData icono, Color color, {bool isFullWidth = false}) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icono, color: color, size: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(valor, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.black87), overflow: TextOverflow.ellipsis),
              ],
            ),
          )
        ],
      ),
    );
  }

  List<BarChartGroupData> _generarDatosGrafico(List<double> montosReales, Color colorBarra, bool esAnual) {
    return List.generate(montosReales.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: montosReales[i],
            color: colorBarra,
            width: esAnual ? 10 : 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          )
        ],
      );
    });
  }
}