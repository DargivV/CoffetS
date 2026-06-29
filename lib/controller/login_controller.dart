import 'package:coffets/models/UsuarioModel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Iniciar sesión con Correo y Contraseña (Existente)
  Future<UsuarioModel?> iniciarSesionEmail(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (userCredential.user != null) {
        return await _obtenerOcrearUsuarioFirestore(userCredential.user!);
      }
      return null;
    } catch (e) {
      print("Error en login Email: $e");
      rethrow;
    }
  }

  // Google sesion
  Future<UsuarioModel?> iniciarSesionGoogle() async {
    try {
      // 1. Iniciar el flujo de autenticación de Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // El usuario canceló el login

      // 2. Obtener los detalles de autenticación de la petición
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Crear una nueva credencial para Firebase Auth
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Iniciar sesión en Firebase con la credencial de Google
      UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        // 5. Buscar en Firestore o crearlo si es nuevo
        return await _obtenerOcrearUsuarioFirestore(userCredential.user!);
      }
      return null;
    } catch (e) {
      print("Error en login Google: $e");
      rethrow;
    }
  }

  // obtener o crear user
  Future<UsuarioModel> _obtenerOcrearUsuarioFirestore(User user) async {
    DocumentSnapshot doc = await _firestore.collection('usuarios').doc(user.uid).get();

    if (doc.exists) {
      return UsuarioModel.fromJson(doc.data() as Map<String, dynamic>, user.uid);
    } else {
      // Si no existe, creamos el documento inicial en Firestore vacío
      UsuarioModel nuevoUsuario = UsuarioModel(
        uid: user.uid,
        nombre: user.displayName?.split(" ").first ?? '',
        apellido: user.displayName?.split(" ").skip(1).join(" ") ?? '',
        correo: user.email ?? '',
        telefono: '',
        codigoAlumno: '',
        grado: '',
        seccion: '',
        rol: 'alumno',
        saldoMonedas: 0.0,
        fotoPerfil: '',
      );

      await _firestore.collection('usuarios').doc(user.uid).set(nuevoUsuario.toJson());

      // RETORNAMOS EL USUARIO PERO MANDAMOS UNA SEÑAL O MARCA (por ejemplo, código de alumno vacío)
      return nuevoUsuario;
    }
  }

  // Cierre de sesión mejorado para limpiar también el rastro de Google
  Future<void> cerrarSesion() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}