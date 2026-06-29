import 'package:coffets/views/adminviews/PedidosAdminView.dart';
import 'package:coffets/views/adminviews/catalogo_homeadmin_view.dart';
import 'package:coffets/views/adminviews/lista_alumnos_view.dart';
import 'package:coffets/views/adminviews/reportes_view.dart';
import 'package:coffets/views/perfil_view.dart';
import 'package:flutter/material.dart';

class AdminLayoutView extends StatefulWidget {
  const AdminLayoutView({Key? key}) : super(key: key);

  @override
  State<AdminLayoutView> createState() => _AdminLayoutViewState();
}

class _AdminLayoutViewState extends State<AdminLayoutView> {
  int _currentIndex = 0;


  Widget _obtenerPantallaAdmin(int index) {
    switch (index) {
      case 0:
        return const CatalogoHomeAdminView(); // Gestión de Inventario
      case 1:
        return const ListaAlumnosView();       // Caja y Recargas Físicas
      case 2:
        return const ReporteView();
      case 3:
        return const PedidosAdminView();       // Validación de Yapes Pendientes
      case 4:
        return const PerfilView();             // Vista de Perfil
      default:
        return const CatalogoHomeAdminView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);

    return Scaffold(

      body: _obtenerPantallaAdmin(_currentIndex),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: vinoColor,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: "Inventario"),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: "Caja/Recargas"),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: "Reportes"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_turned_in), label: "Validar Yapes"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}