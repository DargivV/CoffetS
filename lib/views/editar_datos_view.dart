import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditarDatosView extends StatefulWidget {
  const EditarDatosView({Key? key}) : super(key: key);

  @override
  State<EditarDatosView> createState() => _EditarDatosViewState();
}

class _EditarDatosViewState extends State<EditarDatosView> {
  final _formKey = GlobalKey<FormState>();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? "";
  bool _isSaving = false;

  // Controladores para los inputs
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _apellidoCtrl = TextEditingController();
  final TextEditingController _telefonoCtrl = TextEditingController();
  final TextEditingController _gradoCtrl = TextEditingController();
  String? _seccionSeleccionada;

  // Lista estricta de opciones
  final List<String> _secciones = ["A", "B", "C", "D"];

  @override
  void initState() {
    super.initState();
    _cargarDatosActuales();
  }

  void _cargarDatosActuales() async {
    var doc = await FirebaseFirestore.instance.collection('usuarios').doc(_uid).get();
    if (doc.exists) {
      var datos = doc.data()!;

      String? seccionFirebase = datos['seccion']?.toString().toUpperCase().trim();

      setState(() {
        _nombreCtrl.text = datos['nombre'] ?? '';
        _apellidoCtrl.text = datos['apellido'] ?? '';
        _telefonoCtrl.text = datos['telefono'] ?? '';
        _gradoCtrl.text = datos['grado'] ?? '';

        // 👈 VALIDACIÓN CLAVE: Si la sección de Firebase no existe en nuestra lista, asigna null para evitar el crash
        if (_secciones.contains(seccionFirebase)) {
          _seccionSeleccionada = seccionFirebase;
        } else {
          _seccionSeleccionada = null;
        }
      });
    }
  }

  void _guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(_uid).update({
        'nombre': _nombreCtrl.text.trim(),
        'apellido': _apellidoCtrl.text.trim(),
        'telefono': _telefonoCtrl.text.trim(),
        'grado': _gradoCtrl.text.trim(),
        'seccion': _seccionSeleccionada,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✨ Datos actualizados con éxito"), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al guardar: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Editar mis Datos", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: vinoColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Información Personal",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  labelText: "Nombre",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (val) => val!.trim().isEmpty ? "Ingresa tu nombre" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _apellidoCtrl,
                decoration: InputDecoration(
                  labelText: "Apellidos",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.people_outline),
                ),
                validator: (val) => val!.trim().isEmpty ? "Ingresa tus apellidos" : null,
              ),
              const SizedBox(height: 16),

              // Dropdowns para Grado y Sección en fila
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _gradoCtrl,
                      decoration: InputDecoration(
                        labelText: "Grado",
                        hintText: "Ej: 5°",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.school_outlined),
                      ),
                      validator: (val) => val!.trim().isEmpty ? "Requerido" : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _seccionSeleccionada,
                      decoration: InputDecoration(
                        labelText: "Sección",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _secciones.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setState(() => _seccionSeleccionada = val),
                      validator: (val) => val == null ? "Requerido" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _telefonoCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Teléfono",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.phone_android_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return "Ingresa tu teléfono";
                  if (val.trim().length < 9) return "Debe tener al menos 9 dígitos";
                  return null;
                },
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _guardarCambios,
                style: ElevatedButton.styleFrom(
                  backgroundColor: vinoColor,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 1,
                ),
                child: const Text("Guardar Cambios", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
              )
            ],
          ),
        ),
      ),
    );
  }
}