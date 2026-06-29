import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SeguridadView extends StatefulWidget {
  const SeguridadView({Key? key}) : super(key: key);

  @override
  State<SeguridadView> createState() => _SeguridadViewState();
}

class _SeguridadViewState extends State<SeguridadView> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _actualCtrl = TextEditingController();
  final TextEditingController _nuevaCtrl = TextEditingController();
  final TextEditingController _repetirCtrl = TextEditingController();

  void _actualizarContrasena() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;

      // 1. Reautenticar al usuario con su contraseña vieja
      AuthCredential credential = EmailAuthProvider.credential(
        email: user!.email!,
        password: _actualCtrl.text,
      );

      await user.reauthenticateWithCredential(credential);

      // 2. Aplicar el cambio con la nueva contraseña
      await user.updatePassword(_nuevaCtrl.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🔒 Contraseña cambiada de forma segura"), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      String msg = "Error al cambiar contraseña.";
      if (e.code == 'wrong-password') msg = "La contraseña actual es incorrecta.";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Seguridad y Contraseña", style: TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: vinoColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Actualiza tu clave de acceso periódicamente.", style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _actualCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Contraseña Actual", border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? "Ingresa tu clave actual" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nuevaCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Nueva Contraseña", border: OutlineInputBorder()),
                validator: (val) => val!.length < 6 ? "Mínimo 6 caracteres" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _repetirCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Repetir Nueva Contraseña", border: OutlineInputBorder()),
                validator: (val) {
                  if (val != _nuevaCtrl.text) return "Las contraseñas no coinciden";
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _actualizarContrasena,
                style: ElevatedButton.styleFrom(
                  backgroundColor: vinoColor,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Modificar Clave", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }
}