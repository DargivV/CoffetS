import 'package:coffets/views/adminviews/PedidosAdminView.dart';
import 'package:coffets/views/adminviews/catalogo_homeadmin_view.dart';
import 'package:coffets/views/adminviews/lista_alumnos_view.dart';
import 'package:coffets/views/widget/admin_layout_view.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coffets/views/carrito_view.dart';
import 'package:coffets/views/mi_saldo_view.dar.dart';
import 'package:coffets/views/perfil_view.dart';
import 'package:coffets/views/registro_view.dart';
import 'package:coffets/views/login_view.dart';
import 'package:coffets/views/widget/AlumnoLayoutView.dart' hide PerfilView;
//ta bonito mi router
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);

    return MaterialApp(
      title: 'Coffets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: vinoColor,
        colorScheme: ColorScheme.fromSeed(seedColor: vinoColor),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
      ),


      home: const RootAuthCheck(),
 //declaramos paginas
      routes: {
        '/login': (context) => const LoginView(),
        '/registro': (context) => const RegistroView(),
        '/alumno_home': (context) => const AlumnoLayoutView(),
        '/carrito': (context) => const CarritoView(),
        '/saldo': (context) => const MiSaldoView(),
        '/Perfil': (context) => const PerfilView(),
        //admin pag
        '/admin_home': (context) => const AdminLayoutView(),
        '/homeadmin': (context) => const CatalogoHomeAdminView(),
        '/listaalumno': (context) => const ListaAlumnosView(),
        '/Pedidosadmin': (context) => const PedidosAdminView(),



      },

      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text("Error: Pantalla no encontrada")),
          ),
        );
      },
    );
  }
}

 //autentificado  de rol
class RootAuthCheck extends StatelessWidget {
  const RootAuthCheck({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
         //verificar si existe user
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          return const LoginView();
        }

       //consultamos rol
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(authSnapshot.data!.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              var datosUsuario = userSnapshot.data!.data() as Map<String, dynamic>;
              String rol = datosUsuario['rol'] ?? 'alumno';


              if (rol == 'admin' || rol == 'profesor') {
                return const AdminLayoutView();//cargar barrita inferior de admin
              }
            }
            // o cargamos la de un simple y sucio alumno comun , ajj
            return const AlumnoLayoutView();
          },
        );
      },
    );
  }
}