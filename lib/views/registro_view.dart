import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegistroView extends StatefulWidget {
  final bool vieneDeGoogle;
  const RegistroView({Key? key, this.vieneDeGoogle = false}) : super(key: key);

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _codigoController = TextEditingController();

  String? _gradoSeleccionado;
  String? _seccionSeleccionada;
  bool _isLoading = false;

  // Listas de datos consistentes
  final List<String> _grados = ["1°", "2°", "3°", "4°", "5°"];
  final List<String> _secciones = ["A", "B", "C", "D","F", "G","H"];

  final Color vinoColor = const Color(0xFF5A001C);

  @override
  void initState() {
    super.initState();

    _codigoController.text = (10000 + DateTime.now().millisecond).toString();
    if (widget.vieneDeGoogle) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        List<String> nombres = (user.displayName ?? "").split(" ");
        _nombreController.text = nombres.isNotEmpty ? nombres[0] : "";
        _apellidoController.text = nombres.length > 1 ? nombres.sublist(1).join(" ") : "";
        _correoController.text = user.email ?? "";
      }
    }
  }

  void _registrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

      if (!widget.vieneDeGoogle) {
        UserCredential credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _correoController.text.trim(),
          password: _passwordController.text.trim(),
        );
        uid = credential.user!.uid;
      }

      await FirebaseFirestore.instance.collection('usuarios').doc(uid).set({
        'nombre': _nombreController.text.trim(),
        'apellido': _apellidoController.text.trim(),
        'correo': _correoController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'codigoAlumno': _codigoController.text.trim(),
        'grado': _gradoSeleccionado,
        'seccion': _seccionSeleccionada,
        'rol': 'alumno',
        'saldoMonedas': 0.0,
        'fotoPerfil': '',
      }, SetOptions(merge: true));

      if (mounted) Navigator.pushReplacementNamed(context, '/alumno_home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al registrar: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Helper para Inputs estilizados
  Widget _buildTextField(TextEditingController controller, String label, {bool isPassword = false, TextInputType type = TextInputType.text, bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        obscureText: isPassword,
        keyboardType: type,
        validator: (value) => value!.isEmpty ? 'Campo obligatorio' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey[200],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(widget.vieneDeGoogle ? "Completa tu Perfil" : "Registro de Alumno",
            style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        backgroundColor: vinoColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Datos Personales", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const SizedBox(height: 16),

              if (!widget.vieneDeGoogle) ...[
                _buildTextField(_correoController, "Correo Electrónico", type: TextInputType.emailAddress),
                _buildTextField(_passwordController, "Contraseña", isPassword: true),
              ],

              _buildTextField(_nombreController, "Nombre"),
              _buildTextField(_apellidoController, "Apellido"),
              _buildTextField(_telefonoController, "Teléfono", type: TextInputType.phone),
              _buildTextField(_codigoController, "Código de Alumno", enabled: false), // Agrega el pará

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: "Grado", border: OutlineInputBorder()),
                      items: _grados.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (val) => setState(() => _gradoSeleccionado = val),
                      validator: (val) => val == null ? 'Seleccione grado' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: "Sección", border: OutlineInputBorder()),
                      items: _secciones.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setState(() => _seccionSeleccionada = val),
                      validator: (val) => val == null ? 'Seleccione sección' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _isLoading ? null : _registrarUsuario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size.fromHeight(55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white))
                    : const Text("Finalizar Registro", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }
}