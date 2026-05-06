import 'package:flutter/material.dart';
import '../models/estacion.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'add_estacion.dart';
import 'login_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Estacion>> futureEstaciones;

  @override
  void initState() {
    super.initState();
    _cargarEstaciones();
  }

  void _cargarEstaciones() {
    futureEstaciones = ApiService().fetchEstaciones();
  }

  void _refrescar() {
    setState(() {
      _cargarEstaciones();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estaciones SMAT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (!mounted) return; // Verificación de seguridad para Web
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Estacion>>(
        future: futureEstaciones,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // Imprime el error para depuración en consola del navegador
            print("Error detectado: ${snapshot.error}"); 
            return const Center(child: Text('❌ Error de conexión con el servidor'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay estaciones registradas'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final est = snapshot.data![index];
                return ListTile(
                  leading: const Icon(Icons.satellite_alt, color: Colors.blue),
                  title: Text(est.nombre),
                  subtitle: Text(est.ubicacion),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btn_add",
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddEstacionScreen()),
              );
              // Si la pantalla de creación devuelve 'true', refrescamos la lista
              if (result == true && mounted) _refrescar(); 
            },
            tooltip: 'Nueva Estación',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "btn_refresh",
            onPressed: _refrescar,
            backgroundColor: Colors.green,
            tooltip: 'Refrescar Lista',
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}