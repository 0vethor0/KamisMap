import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import '../models/punto_inspeccion.dart';
import '../services/export_service.dart';

class ExportarScreen extends StatefulWidget {
  final List<PuntoInspeccion> puntos;

  const ExportarScreen({super.key, required this.puntos});

  @override
  State<ExportarScreen> createState() => _ExportarScreenState();
}

class _ExportarScreenState extends State<ExportarScreen> {
  bool _isExporting = false;
  String _exportMessage = '';

  // Ejecuta la exportación según el formato elegido
  Future<void> _handleExport(String format) async {
    setState(() {
      _isExporting = true;
      _exportMessage = 'Generando archivo $format...';
    });

    try {
      String filePath = '';
      if (format == 'PDF') {
        filePath = await ExportService.exportToPdf(widget.puntos);
      } else if (format == 'Excel') {
        filePath = await ExportService.exportToExcel(widget.puntos);
      } else if (format == 'Word') {
        filePath = await ExportService.exportToWord(widget.puntos);
      }

      setState(() {
        _isExporting = false;
      });

      if (mounted) {
        _showSuccessDialog(format, filePath);
      }
    } catch (e) {
      setState(() {
        _isExporting = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar a $format: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Diálogo de éxito con opciones para abrir o compartir
  void _showSuccessDialog(String format, String filePath) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151B2D),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF00F2FE)),
            const SizedBox(width: 10),
            Text(
              '$format Generado',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          'El archivo se ha guardado localmente de forma segura en:\n\n${filePath.split('/').last}',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: Colors.grey)),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Share.shareXFiles([
                XFile(filePath),
              ], text: 'Reporte de Inspección $format');
            },
            icon: const Icon(Icons.share, size: 16, color: Color(0xFF00F2FE)),
            label: const Text(
              'Compartir',
              style: TextStyle(color: Color(0xFF00F2FE)),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF00F2FE)),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              OpenFile.open(filePath);
            },
            icon: const Icon(Icons.open_in_new, size: 16, color: Colors.black),
            label: const Text('Abrir', style: TextStyle(color: Colors.black)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00F2FE),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.puntos.length;
    final realizados = widget.puntos.where((p) => p.estaInspeccionado).length;
    final pendientes = total - realizados;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151B2D),
        title: const Text('Exportar Reportes'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Cuadro de Resumen de datos
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF151B2D),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resumen de Datos a Exportar',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Puntos de Ruta', '$total', Colors.white),
                        _buildStat(
                          'Inspeccionados',
                          '$realizados',
                          Colors.green,
                        ),
                        _buildStat(
                          'Pendientes',
                          '$pendientes',
                          Colors.redAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Formatos de Exportación Disponibles',
                style: TextStyle(
                  color: Color(0xFF00F2FE),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),

              // 1. CARD PDF
              _buildExportCard(
                title: 'Reporte Técnico PDF',
                description:
                    'Incluye toda la información estructurada, observaciones y la galería de fotos capturadas por cada punto.',
                icon: Icons.picture_as_pdf,
                color: Colors.redAccent,
                onTap: () => _handleExport('PDF'),
              ),
              const SizedBox(height: 16),

              // 2. CARD EXCEL
              _buildExportCard(
                title: 'Matriz Tabular Excel (.xlsx)',
                description:
                    'Genera una hoja de cálculo limpia con los datos de las inspecciones en formato de tabla para procesamiento analítico.',
                icon: Icons.table_view_rounded,
                color: Colors.green,
                onTap: () => _handleExport('Excel'),
              ),
              const SizedBox(height: 16),

              // 3. CARD WORD
              _buildExportCard(
                title: 'Documento Word (.docx)',
                description:
                    'Crea un reporte institucional en formato Word compatible con suites ofimáticas offline. Ideal para firmas oficiales.',
                icon: Icons.description_rounded,
                color: Colors.blueAccent,
                onTap: () => _handleExport('Word'),
              ),
            ],
          ),

          // Pantalla de carga superpuesta al exportar
          if (_isExporting)
            Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF00F2FE)),
                    const SizedBox(height: 20),
                    Text(
                      _exportMessage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Este proceso se ejecuta 100% offline localmente.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildExportCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151B2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Center(
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white24,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
