import 'package:coffets/views/carrito_view.dart';
import 'package:coffets/views/catalogo_home_view.dart';
import 'package:coffets/views/mi_saldo_view.dar.dart';
import 'package:coffets/views/perfil_view.dart';
import 'package:flutter/material.dart';

class AlumnoLayoutView extends StatefulWidget {
  const AlumnoLayoutView({Key? key}) : super(key: key);

  @override
  State<AlumnoLayoutView> createState() => _AlumnoLayoutViewState();
}

class _AlumnoLayoutViewState extends State<AlumnoLayoutView> {
  int _currentIndex = 0;

  Widget _obtenerPantalla(int index) {
    switch (index) {
      case 0:
        return const CatalogoHomeView();
      case 1:
        return const CarritoView();
      case 2:
        return const MiSaldoView();
      case 3:
        return const PerfilView();
      default:
        return const CatalogoHomeView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color vinoColor = const Color(0xFF5A001C);

    return Scaffold(
      body: _obtenerPantalla(_currentIndex),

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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Carrito"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Saldo"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}