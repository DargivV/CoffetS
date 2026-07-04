import 'package:coffets/controller/login_controller.dart';
import 'package:coffets/models/UsuarioModel.dart';
import 'package:coffets/views/registro_view.dart';
import 'package:flutter/material.dart';

class LoginView extends StatefulWidget {
  const LoginView({Key? key}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final LoginController _loginController = LoginController();

  bool _isLoading = false;
  bool _obscureText = true;

  // Paleta de colores institucional
  final Color vinoColor = const Color(0xFF5A001C);

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      UsuarioModel? usuario = await _loginController.iniciarSesionEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (usuario != null) {
        if (usuario.rol == 'admin' || usuario.rol == 'profesor') {
          Navigator.pushReplacementNamed(context, '/admin_home');
        } else {
          Navigator.pushReplacementNamed(context, '/alumno_home');
        }
      } else {
        _showErrorSnackBar("No se encontraron datos del usuario.");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar("Error al iniciar sesión. Verifica tus credenciales.");
    }
  }

  void _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      UsuarioModel? usuario = await _loginController.iniciarSesionGoogle();

      setState(() => _isLoading = false);

      if (usuario != null) {
        if (usuario.codigoAlumno.isEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const RegistroView(vieneDeGoogle: true)),
          );
        } else {
          if (usuario.rol == 'admin' || usuario.rol == 'profesor') {
            Navigator.pushReplacementNamed(context, '/admin_home');
          } else {
            Navigator.pushReplacementNamed(context, '/alumno_home');
          }
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar("Error al conectar con Google.");
    }
  }

  void _showErrorSnackBar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final double pantallaAlto = mediaQuery.size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Form(
                  key: _formKey,
                  child: AutofillGroup( //agurpamos
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: pantallaAlto * 0.01),

                      // ================= LOGO PRINCIPAL ÚNICO =================
                      Center(
                        child: Container(
                          height: pantallaAlto * 0.30, // Escala proporcionalmente
                          constraints: const BoxConstraints(maxHeight: 200, minHeight: 80),
                          child: Image.asset(
                            'assets/images/cafeterialogo.jpeg',
                            fit: BoxFit.contain,
                            errorBuilder: (context, _, __) => Icon(Icons.school, size: 70, color: vinoColor),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Títulos
                      FractionallySizedBox(
                        widthFactor: 0.6, // Ancho fijo compacto
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: vinoColor,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "COLEGIO NACIONAL",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                "ALFONSO UGARTE",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: pantallaAlto * 0.04),

                      // ================= CAMPOS DE INPUTS =================
                      TextFormField(
                        controller: _emailController,
                        autofillHints: const [AutofillHints.email], //pa guardar los login en tu fono
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico Académico',
                          prefixIcon: Icon(Icons.email_outlined, color: vinoColor),
                          labelStyle: TextStyle(color: Colors.grey[600]),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: vinoColor, width: 1.5),
                          ),
                        ),
                        validator: (value) => (value == null || !value.contains('@')) ? 'Ingresa un correo válido' : null,
                      ),
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: _passwordController,
                        autofillHints: const [AutofillHints.password],//guardar en el fono la contra
                        obscureText: _obscureText,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: vinoColor),
                          labelStyle: TextStyle(color: Colors.grey[600]),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey),
                            onPressed: () => setState(() => _obscureText = !_obscureText),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: vinoColor, width: 1.5),
                          ),
                        ),
                        validator: (value) => (value == null || value.length < 6) ? 'Mínimo 6 caracteres' : null,
                      ),

                      const SizedBox(height: 28),

                      // ================= BOTÓN ACCESO =================
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: vinoColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 1,
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Text("Iniciar Sesión", style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                      ),
                      const SizedBox(height: 14),

                      // ================= BOTÓN GOOGLE =================
                      OutlinedButton(
                        onPressed: _isLoading ? null : _handleGoogleLogin,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          backgroundColor: Colors.grey[50],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.g_mobiledata_rounded, size: 24, color: Colors.redAccent),
                            ),
                            const SizedBox(width: 8),
                            Text(
                                "Continuar con Gmail",
                                style: TextStyle(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.w600, letterSpacing: 0.2)
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: pantallaAlto * 0.05),

                      // ================= ENLACE DE REGISTRO =================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("¿No tienes una cuenta? ", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegistroView(vieneDeGoogle: false)),
                              );
                            },
                            child: Text(
                              "Regístrate aquí",
                              style: TextStyle(
                                color: vinoColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: pantallaAlto * 0.02),
                    ],
                  ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}