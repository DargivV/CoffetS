import 'package:coffets/controller/perfil_controller.dart).dart';
import 'package:coffets/views/carta_user_view.dart';
import 'package:coffets/views/editar_datos_view.dart';
import 'package:coffets/views/seguridad_view.dart';
import 'package:coffets/views/pedidos_view.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({Key? key}) : super(key: key);

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  // Instanciamos nuestro controlador separado
  final PerfilController _perfilController = PerfilController();
  bool _subiendoFoto = false;

  final Color vinoColor = const Color(0xFF5A001C);
  final Color amarilloColor = const Color(0xFFFFCC00);

  void _cerrarSesionAplication(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  //admin rooot de user
  void _abrirGestionUsuarios(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Gestión de Usuarios", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: vinoColor)),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var userDoc = snapshot.data!.docs[index];
                      var userData = userDoc.data() as Map<String, dynamic>;
                      bool isAdmin = userData['rol'] == 'admin';

                      return ListTile(
                        title: Text("${userData['nombre']} ${userData['apellido']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Rol: ${userData['rol']}"),
                        trailing: Switch(
                          activeColor: vinoColor,
                          value: isAdmin,
                          onChanged: (val) {
                            FirebaseFirestore.instance.collection('usuarios').doc(userDoc.id).update({
                              'rol': val ? 'admin' : 'alumno'
                            });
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
      ),
    );
  }



  Future<void> _cambiarImagenPerfil() async {
    setState(() => _subiendoFoto = true);

    bool exito = await _perfilController.actualizarFotoPerfil();

    setState(() => _subiendoFoto = false);

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✨ Foto de perfil actualizada"), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Fondo sutil para mejorar el contraste de tarjetas
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: _perfilController.obtenerDatosUsuarioStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("No se pudo cargar la información."));
            }

            var datos = snapshot.data!.data() as Map<String, dynamic>? ?? {};
            String nombreCompleto = "${datos['nombre'] ?? 'Usuario'} ${datos['apellido'] ?? ''}";
            String correo = datos['correo'] ?? 'Sin correo';
            String telefono = datos['telefono'] ?? 'Sin número';
            String? fotoBase64 = datos['fotoPerfil'];

            String rol = datos['rol'] ?? 'alumno';
            bool esPersonal = (rol == 'admin' || rol == 'profesor');

            String gradoSeccion = "";
            if (!esPersonal && datos['grado'] != null) {
              gradoSeccion = "${datos['grado']} de Secundaria - \"${datos['seccion'] ?? 'A'}\"";
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: Column(
                children: [
                  // ================= CABECERA DE PERFIL MODERNA =================
                  Row(
                    children: [
                      // Avatar interactivo con disparador de imagen integrado
                      GestureDetector(
                        onTap: _subiendoFoto ? null : _cambiarImagenPerfil,
                        child: Stack(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: amarilloColor,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: ClipOval(
                                child: _subiendoFoto
                                    ? const Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                                    : _perfilController.obtenerWidgetFotoPerfil(fotoBase64, vinoColor),
                              ),
                            ),
                            // Indicador visual flotante de cámara
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                    color: vinoColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5)
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nombreCompleto,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              rol == 'admin' ? "Administrador" : (rol == 'profesor' ? "Profesor" : "Estudiante"),
                              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            if (!esPersonal && gradoSeccion.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                    color: vinoColor.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(20)
                                ),
                                child: Text(
                                    gradoSeccion,
                                    style: TextStyle(color: vinoColor, fontSize: 11, fontWeight: FontWeight.w600)
                                ),
                              )
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ================= BLOQUE TARJETA DE CONTACTO =================
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[100]!),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(Icons.email_outlined, color: vinoColor),
                            title: const Text("Correo electrónico", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                            subtitle: Text(correo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Divider(color: Colors.grey[100], height: 1),
                          ),
                          ListTile(
                            leading: Icon(Icons.phone_android_rounded, color: vinoColor),
                            title: const Text("Teléfono de contacto", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                            subtitle: Text(telefono, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                  const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Ajustes de cuenta", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87, letterSpacing: 0.3))
                  ),
                  const SizedBox(height: 10),

                  // ================= MENÚ DE OPCIONES ESTILIZADO =================
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[100]!),
                    ),
                    child: Column(
                      children: [
                        _buildElementoMenu(Icons.assignment_ind_outlined, "Editar información personal", () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const EditarDatosView()));
                        }),
                        if (!esPersonal) ...[
                          _buildDivider(),
                          _buildElementoMenu(Icons.receipt_long_outlined, "Mis pedidos en taquilla", () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const PedidosView()));
                          }),
                        ],

                        // --- AQUÍ ESTÁ EL CAMBIO: Verificación de rol ---
                        if (rol == 'admin') ...[
                          _buildDivider(),
                          _buildElementoMenu(Icons.admin_panel_settings_rounded, "Gestionar Usuarios", () {
                            _abrirGestionUsuarios(context);
                          }),
                        ],

                        _buildDivider(),
                        _buildElementoMenu(Icons.security_rounded, "Centro de seguridad", () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const SeguridadView()));
                        }),
                        _buildDivider(),
                        _buildElementoMenu(Icons.qr_code_rounded, "Ver mi Carné / QR Digital", () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const CartaUser()));
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ================= BOTÓN DE SALIDA DE CUENTA =================
                  OutlinedButton.icon(
                    onPressed: () => _cerrarSesionAplication(context),
                    icon: const Icon(Icons.logout_rounded, color: Colors.red, size: 18),
                    label: const Text("CERRAR SESIÓN", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.8)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: BorderSide(color: Colors.red.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      backgroundColor: Colors.red.withOpacity(0.02),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildElementoMenu(IconData icono, String titulo, VoidCallback accion) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: vinoColor.withOpacity(0.06), borderRadius: BorderRadius.circular(10)),
        child: Icon(icono, color: vinoColor, size: 20),
      ),
      title: Text(titulo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
      trailing: Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey[400]),
      onTap: accion,
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 56.0, right: 16),
      child: Divider(color: Colors.grey[50], height: 1),
    );
  }
}