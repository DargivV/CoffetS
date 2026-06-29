import 'package:coffets/controller/lista_alumnos_controller.dart';
import 'package:coffets/views/adminviews/recargar_alumno_view.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ListaAlumnosView extends StatefulWidget {
  const ListaAlumnosView({Key? key}) : super(key: key);

  @override
  State<ListaAlumnosView> createState() => _ListaAlumnosViewState();
}

class _ListaAlumnosViewState extends State<ListaAlumnosView> {
  final ListaAlumnosController _controller = ListaAlumnosController();

  final TextEditingController _searchCtrl = TextEditingController();
  String _filtroBusqueda = "";

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);

  bool _qrEscaneado = false;

  void _escanearQRAlumno() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (modalContext) {
        return FractionallySizedBox(
          heightFactor: 0.7,
          child: CameraModalWidget(
            controller: _controller,
            rootContext: context, // Pasamos el contexto   la pantalla principal
            onScanCompleted: () {
              if (mounted) setState(() {});
            },
          ),
        );
      },
    );
  }
  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Control de Alumnos", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: vinoColor,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          // ================= BARRA DE BÚSQUEDA Y BOTÓN QR =================
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: "Buscar por nombre o código...",
                      prefixIcon: Icon(Icons.search, color: vinoColor),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _filtroBusqueda = val.toLowerCase();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _escanearQRAlumno,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: amarilloColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(color: amarilloColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))
                        ]
                    ),
                    child: Icon(Icons.qr_code_scanner_rounded, color: vinoColor, size: 24),
                  ),
                ),
              ],
            ),
          ),

          // Listar alumnos , ne tiempo real
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _controller.obtenerAlumnosStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No hay alumnos registrados en la base de datos."));
                }

                // Filtrado dinámico en la vista por Nombre, Apellido o Código numérico escolar
                final docsFiltrados = snapshot.data!.docs.where((doc) {
                  var datos = doc.data() as Map<String, dynamic>;
                  String nombre = (datos['nombre'] ?? '').toString().toLowerCase();
                  String apellido = (datos['apellido'] ?? '').toString().toLowerCase();
                  String codigoEscolar = (datos['codigoAlumno'] ?? '').toString().toLowerCase();

                  return nombre.contains(_filtroBusqueda) ||
                      apellido.contains(_filtroBusqueda) ||
                      codigoEscolar.contains(_filtroBusqueda);
                }).toList();

                if (docsFiltrados.isEmpty) {
                  return const Center(
                    child: Text("No se encontraron alumnos coincidentes.", style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docsFiltrados.length,
                  itemBuilder: (context, index) {
                    var doc = docsFiltrados[index];
                    var alumno = doc.data() as Map<String, dynamic>;

                    String nombreCompleto = "${alumno['nombre'] ?? 'Sin Nombre'} ${alumno['apellido'] ?? ''}";
                    String gradoSeccion = "Grado: ${alumno['grado'] ?? 'N/A'} - ${alumno['seccion'] ?? 'N/A'}";
                    double saldo = (alumno['saldoMonedas'] ?? 0.0).toDouble();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor: vinoColor.withOpacity(0.08),
                          child: Text(
                            alumno['nombre']?[0].toUpperCase() ?? 'A',
                            style: TextStyle(color: vinoColor, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        title: Text(nombreCompleto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(gradoSeccion, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Saldo actual", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 2),
                            Text(
                              "S/ ${saldo.toStringAsFixed(2)}",
                              style: TextStyle(fontWeight: FontWeight.bold, color: vinoColor, fontSize: 14),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecargarAlumnoView(
                                alumnoId: doc.id,
                                alumnoData: alumno,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CameraModalWidget extends StatefulWidget {
  final ListaAlumnosController controller;
  final BuildContext rootContext;
  final VoidCallback onScanCompleted;

  const CameraModalWidget({
    Key? key,
    required this.controller,
    required this.rootContext,
    required this.onScanCompleted,
  }) : super(key: key);

  @override
  State<CameraModalWidget> createState() => _CameraModalWidgetState();
}

class _CameraModalWidgetState extends State<CameraModalWidget> {
  bool _yaProcesado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Escanear QR de Alumno", style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: MobileScanner(
        onDetect: (capture) async {
          if (_yaProcesado) return;

          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String? codigoScaneado = barcodes.first.rawValue;

            if (codigoScaneado != null && codigoScaneado.isNotEmpty) {
              _yaProcesado = true;

              // Capturamos el messenger
              final messenger = ScaffoldMessenger.of(widget.rootContext);

              Navigator.pop(context);

              messenger.showSnackBar(
                const SnackBar(
                    content: Text("Validando alumno escaneado..."),
                    duration: Duration(milliseconds: 700)
                ),
              );

              // Consulta asíncrona a Firebase
              final QueryDocumentSnapshot? docAlumno =
              await widget.controller.obtenerDocAlumnoPorCodigo(codigoScaneado);

              if (widget.rootContext.mounted) {
                if (docAlumno != null) {
                  Navigator.push(
                    widget.rootContext,
                    MaterialPageRoute(
                      builder: (ctx) => RecargarAlumnoView(
                        alumnoId: docAlumno.id,
                        alumnoData: docAlumno.data() as Map<String, dynamic>,
                      ),
                    ),
                  );
                } else {
                  messenger.showSnackBar(
                    const SnackBar(
                        content: Text("Código de alumno no encontrado"),
                        backgroundColor: Colors.red
                    ),
                  );
                }
              }
              widget.onScanCompleted();
            }
          }
        },
      ),
    );
  }
}