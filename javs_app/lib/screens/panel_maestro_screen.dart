import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'admin/analitica_olap_screen.dart';
import 'crear_cuestionario_screen.dart';
import 'ranking_screen.dart';
import 'sala_espera_screen.dart';

class PanelMaestroScreen extends StatefulWidget {
  final int idMaestro;
  final String nombreMaestro;

  const PanelMaestroScreen({
    super.key,
    required this.idMaestro,
    required this.nombreMaestro,
  });

  @override
  State<PanelMaestroScreen> createState() => _PanelMaestroScreenState();
}

class _PanelMaestroScreenState extends State<PanelMaestroScreen> {
  late Future<List<dynamic>> _cuestionariosFuture;

  @override
  void initState() {
    super.initState();
    _recargarCuestionarios();
  }

  void _recargarCuestionarios() {
    setState(() {
      _cuestionariosFuture = ApiService.obtenerCuestionarios();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF46178F),
        foregroundColor: Colors.white,
        title: Text('Hola, ${widget.nombreMaestro}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Estadísticas de Desempeño',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const AnaliticaOlapScreen(mostrarCubo3d: false),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _recargarCuestionarios,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await AuthService.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final creado = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CrearCuestionarioScreen(maestroId: widget.idMaestro),
            ),
          );

          if (creado == true && mounted) {
            _recargarCuestionarios();
          }
        },
        backgroundColor: const Color(0xFF46178F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Cuestionario'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _cuestionariosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final lista = snapshot.data ?? [];
          if (lista.isEmpty) {
            return const Center(
              child: Text('No hay cuestionarios creados aún.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final q = lista[index];
              final String codigo = q['codigoAcceso'] ?? '------';
              final String titulo = q['titulo'] ?? 'Sin título';
              final int idCuestionario = q['idCuestionario'];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        backgroundColor: Colors.amber.shade100,
                        label: Text(
                          'CÓDIGO: $codigo',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SalaEsperaScreen(
                                      idCuestionario: idCuestionario,
                                      tituloSala: titulo,
                                      codigoAcceso: codigo,
                                      esMaestro: true,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF26890C),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.groups_rounded),
                              label: const Text('Abrir Sala'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RankingScreen(
                                    idCuestionario: idCuestionario,
                                    tituloSala: titulo,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.emoji_events),
                            label: const Text('Podio'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
