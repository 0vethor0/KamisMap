import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/punto_inspeccion.dart';
import '../widgets/punto_card.dart';
import 'formulario_screen.dart';
import 'mapa_screen.dart';
import 'exportar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PuntoInspeccion> _puntos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPuntos();
  }

  // Carga los puntos unificados (estáticos + sqlite)
  Future<void> _loadPuntos() async {
    setState(() => _isLoading = true);
    final puntos = await DatabaseHelper.instance.getMergedPuntos();
    setState(() {
      _puntos = puntos;
      _isLoading = false;
    });
  }

  // Calcula estadísticas de avance
  int get _inspeccionadosCount =>
      _puntos.where((p) => p.estaInspeccionado).length;
  double get _progressPercentage =>
      _puntos.isEmpty ? 0.0 : _inspeccionadosCount / _puntos.length;

  // Confirmar y resetear datos de SQLite para volver a probar
  Future<void> _resetAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151B2D),
        title: const Text(
          '¿Resetear Datos?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Se eliminarán todas las inspecciones y fotos guardadas localmente.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar Todo'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.clearAllData();
      _loadPuntos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Base de datos reseteada con éxito')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151B2D),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ruta Arístides Bastidas',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Guía de Inspección Offline',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00F2FE)),
            tooltip: 'Sincronizar/Cargar',
            onPressed: _loadPuntos,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            tooltip: 'Borrar Datos',
            onPressed: _resetAllData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00F2FE)),
            )
          : Column(
              children: [
                // Panel de progreso
                _buildProgressHeader(),

                // Listado de puntos
                Expanded(
                  child: _puntos.isEmpty
                      ? const Center(
                          child: Text(
                            'No se encontraron puntos en la ruta.',
                            style: TextStyle(color: Colors.white60),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _puntos.length,
                          itemBuilder: (ctx, index) {
                            final punto = _puntos[index];
                            return PuntoCard(
                              punto: punto,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        FormularioScreen(punto: punto),
                                  ),
                                );
                                _loadPuntos();
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  // Widget para mostrar el estado de avance en la parte superior
  Widget _buildProgressHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF151B2D), Color(0xFF1F2942)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00F2FE).withValues(alpha: 0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progreso de Inspección',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                '$_inspeccionadosCount de ${_puntos.length}',
                style: const TextStyle(
                  color: Color(0xFF00F2FE),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _progressPercentage,
              minHeight: 12,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF00F2FE),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Completado: ${(_progressPercentage * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // Acciones en la barra inferior (Mapa y Reportes)
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF151B2D),
        border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MapaScreen(puntos: _puntos),
                  ),
                );
              },
              icon: const Icon(Icons.map_rounded, color: Colors.black),
              label: const Text(
                'Ver Mapa Offline',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00F2FE),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ExportarScreen(puntos: _puntos),
                  ),
                );
              },
              icon: const Icon(Icons.share_rounded, color: Color(0xFF00F2FE)),
              label: const Text(
                'Exportar Reporte',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF00F2FE)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
