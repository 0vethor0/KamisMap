import 'package:flutter/material.dart';
import '../models/punto_inspeccion.dart';

class PuntoCard extends StatelessWidget {
  final PuntoInspeccion punto;
  final VoidCallback onTap;

  const PuntoCard({super.key, required this.punto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isDone = punto.estaInspeccionado;

    // Colores basados en la clasificación final
    Color badgeColor = Colors.grey;
    String badgeText = '';
    if (isDone && punto.clasificacionFinal != null) {
      badgeText = punto.clasificacionFinal!;
      if (badgeText.contains('Aprobado con')) {
        badgeColor = Colors.amber;
      } else if (badgeText.contains('Aprobado')) {
        badgeColor = Colors.green;
      } else {
        badgeColor = Colors.red;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: const Color(0xFF151B2D),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDone
              ? const Color(0xFF00F2FE).withValues(alpha: 0.3)
              : Colors.white10,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Número de Orden
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDone
                      ? const Color(0xFF00F2FE).withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDone ? const Color(0xFF00F2FE) : Colors.white24,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    punto.orden.toString(),
                    style: TextStyle(
                      color: isDone ? const Color(0xFF00F2FE) : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Información del Punto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          punto.id,
                          style: const TextStyle(
                            color: Color(0xFF00F2FE),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            punto.nombre,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lat: ${punto.lat.toStringAsFixed(6)}, Lon: ${punto.lon.toStringAsFixed(6)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),

                    if (isDone) ...[
                      const SizedBox(height: 8),
                      // Badge de estado
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeColor, width: 1),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Estado de Completado
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: isDone ? const Color(0xFF00F2FE) : Colors.white30,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
