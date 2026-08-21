import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/punto_inspeccion.dart';
import '../data/ruta_aristides.dart';

class ExportService {
  // ==========================================
  // EXPORTACIÓN A PDF (con fotos)
  // ==========================================
  static Future<String> exportToPdf(List<PuntoInspeccion> puntos) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Estilo general
    final primaryColor = PdfColor.fromHex('#00695C'); // Verde oscuro
    final secondaryColor = PdfColor.fromHex('#26A69A'); // Verde claro
    final accentColor = PdfColor.fromHex('#E0F2F1');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Encabezado principal
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 12),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.teal, width: 2),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'REPORTE TÉCNICO DE INSPECCIÓN RUTA',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Municipio: $municipioDefault | Estado: $estadoDefault',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                      pw.Text(
                        'MODO OFFLINE',
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Resumen de la Ruta
            pw.Text(
              'Resumen de la Inspección',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildPdfSummaryCard(
                  'PUNTOS TOTALES',
                  '${puntos.length}',
                  accentColor,
                  primaryColor,
                ),
                _buildPdfSummaryCard(
                  'INSPECCIONADOS',
                  '${puntos.where((p) => p.estaInspeccionado).length}',
                  accentColor,
                  primaryColor,
                ),
                _buildPdfSummaryCard(
                  'PENDIENTES',
                  '${puntos.where((p) => !p.estaInspeccionado).length}',
                  accentColor,
                  primaryColor,
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Detalles de cada punto
            pw.Text(
              'Detalles por Punto de Control',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),
            pw.SizedBox(height: 10),

            // Listado de puntos
            pw.ListView.builder(
              itemCount: puntos.length,
              itemBuilder: (pw.Context context, int index) {
                final punto = puntos[index];
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 24),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(6),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Encabezado del punto
                      pw.Container(
                        color: accentColor,
                        padding: const pw.EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              '${punto.id}: ${punto.nombre}',
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            pw.Text(
                              punto.estaInspeccionado
                                  ? 'INSPECCIONADO'
                                  : 'PENDIENTE',
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                                color: punto.estaInspeccionado
                                    ? PdfColors.green800
                                    : PdfColors.red800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.SizedBox(height: 8),

                      // Coordenadas
                      pw.Text(
                        'Coordenadas: Lat ${punto.lat.toStringAsFixed(6)}, Lon ${punto.lon.toStringAsFixed(6)} | Orden de Ruta: #${punto.orden}',
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 8),

                      if (punto.estaInspeccionado) ...[
                        // Tabla de campos
                        pw.Table(
                          border: pw.TableBorder.all(
                            color: PdfColors.grey200,
                            width: 0.5,
                          ),
                          columnWidths: {
                            0: const pw.FlexColumnWidth(2.5),
                            1: const pw.FlexColumnWidth(3.5),
                          },
                          children: [
                            _buildPdfTableRow(
                              'Técnico Responsable',
                              '${punto.tecnicoResponsable} (C.I: ${punto.cedula})',
                            ),
                            _buildPdfTableRow(
                              'Cámaras Encontradas',
                              '${punto.cantidadCamaras} | Estado: ${punto.estadoCamaras}',
                            ),
                            _buildPdfTableRow(
                              'Estado del Lugar',
                              '${punto.estadoLugar}',
                            ),
                            _buildPdfTableRow(
                              'Infraestructura',
                              '¿Hay Luz?: ${punto.hayLuzElectrica == true ? "Sí" : "No"}\n'
                                  'Conexiones: ${punto.tiposConexion.isEmpty ? "Ninguna" : punto.tiposConexion.join(", ")}\n'
                                  'Contacto: ${punto.empresaContactar ?? "N/A"}\n'
                                  'Permisos: ${punto.permisosTramitar ?? "Ninguno"}',
                            ),
                            _buildPdfTableRow(
                              'Entorno y Riesgos',
                              punto.entornoRiesgos.isEmpty
                                  ? 'Sin riesgos identificados'
                                  : punto.entornoRiesgos.join(', '),
                            ),
                            _buildPdfTableRow(
                              'Mantenimiento',
                              '¿Se realizó?: ${punto.seRealizoMantenimiento == true ? "Sí" : "No"}\n'
                                  'Fecha: ${punto.fechaMantenimiento != null ? dateFormat.format(punto.fechaMantenimiento!) : "N/A"}\n'
                                  'Detalle: ${punto.detalleMantenimiento ?? "N/A"}',
                            ),
                            _buildPdfTableRow(
                              'Clasificación Final',
                              '${punto.clasificacionFinal}\n'
                                  'Observaciones: ${punto.observacionesGenerales ?? "Sin observaciones"}',
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 10),

                        // Renderizado de fotos si existen
                        if (punto.fotosPaths.isNotEmpty) ...[
                          pw.Text(
                            'Fotos de Inspección:',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.GridView(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.3,
                            children: punto.fotosPaths.map((path) {
                              final file = File(path);
                              if (file.existsSync()) {
                                try {
                                  final bytes = file.readAsBytesSync();
                                  return pw.Container(
                                    decoration: pw.BoxDecoration(
                                      border: pw.Border.all(
                                        color: PdfColors.grey400,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: pw.Image(
                                      pw.MemoryImage(bytes),
                                      fit: pw.BoxFit.cover,
                                    ),
                                  );
                                } catch (e) {
                                  return pw.Center(
                                    child: pw.Text(
                                      '[Error al cargar foto]',
                                      style: const pw.TextStyle(fontSize: 8),
                                    ),
                                  );
                                }
                              } else {
                                return pw.Center(
                                  child: pw.Text(
                                    '[Foto no encontrada]',
                                    style: const pw.TextStyle(fontSize: 8),
                                  ),
                                );
                              }
                            }).toList(),
                          ),
                        ],
                      ] else ...[
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 10),
                          child: pw.Text(
                            'Punto no inspeccionado. Sin datos disponibles.',
                            style: pw.TextStyle(
                              fontSize: 11,
                              fontStyle: pw.FontStyle.italic,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ];
        },
      ),
    );

    // Guardar el PDF en el directorio temporal
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/Reporte_Ruta_Aristides_Bastidas.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  static pw.Widget _buildPdfSummaryCard(
    String title,
    String value,
    PdfColor bg,
    PdfColor text,
  ) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 9,
              color: text,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 18,
              color: text,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  static pw.TableRow _buildPdfTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 9)),
        ),
      ],
    );
  }

  // ==========================================
  // EXPORTACIÓN A EXCEL (.xlsx)
  // ==========================================
  static Future<String> exportToExcel(List<PuntoInspeccion> puntos) async {
    final Excel excel = Excel.createExcel();

    // Eliminar la pestaña por defecto
    excel.rename('Sheet1', 'Detalle Inspeccion');
    final Sheet sheet = excel['Detalle Inspeccion'];

    // Estilo cabecera
    final cellStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#00695C'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
    );

    // Cabeceras de columna
    final headers = [
      'ID Punto',
      'Nombre',
      'Orden',
      'Latitud',
      'Longitud',
      'Técnico',
      'Cédula',
      'Cantidad Cámaras',
      'Estado Cámaras',
      'Estado Lugar',
      'Luz Eléctrica',
      'Conexión',
      'Empresa Contactar',
      'Permisos Tramitar',
      'Riesgos del Entorno',
      'Mantenimiento Realizado',
      'Fecha Mantenimiento',
      'Detalle Mantenimiento',
      'Clasificación Final',
      'Observaciones',
      'Cantidad Fotos',
    ];

    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    // Aplicar estilos a la cabecera
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
      );
      cell.cellStyle = cellStyle;
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Añadir filas
    for (final punto in puntos) {
      sheet.appendRow([
        TextCellValue(punto.id),
        TextCellValue(punto.nombre),
        IntCellValue(punto.orden),
        DoubleCellValue(punto.lat),
        DoubleCellValue(punto.lon),
        TextCellValue(punto.tecnicoResponsable ?? 'N/A'),
        TextCellValue(punto.cedula ?? 'N/A'),
        IntCellValue(punto.cantidadCamaras ?? 0),
        TextCellValue(punto.estadoCamaras ?? 'N/A'),
        TextCellValue(punto.estadoLugar ?? 'N/A'),
        TextCellValue(
          punto.hayLuzElectrica == null
              ? 'N/A'
              : (punto.hayLuzElectrica! ? 'Sí' : 'No'),
        ),
        TextCellValue(
          punto.tiposConexion.isEmpty ? 'N/A' : punto.tiposConexion.join(', '),
        ),
        TextCellValue(punto.empresaContactar ?? 'N/A'),
        TextCellValue(punto.permisosTramitar ?? 'N/A'),
        TextCellValue(
          punto.entornoRiesgos.isEmpty
              ? 'N/A'
              : punto.entornoRiesgos.join(', '),
        ),
        TextCellValue(
          punto.seRealizoMantenimiento == null
              ? 'N/A'
              : (punto.seRealizoMantenimiento! ? 'Sí' : 'No'),
        ),
        TextCellValue(
          punto.fechaMantenimiento != null
              ? dateFormat.format(punto.fechaMantenimiento!)
              : 'N/A',
        ),
        TextCellValue(punto.detalleMantenimiento ?? 'N/A'),
        TextCellValue(punto.clasificacionFinal ?? 'N/A'),
        TextCellValue(punto.observacionesGenerales ?? 'N/A'),
        IntCellValue(punto.fotosPaths.length),
      ]);
    }

    // Autoajustar anchos mínimos
    for (int i = 0; i < headers.length; i++) {
      sheet.setColumnWidth(i, 20.0);
    }

    final fileBytes = excel.save();
    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/Reporte_Inspeccion_Aristides_Bastidas.xlsx',
    );
    await file.writeAsBytes(fileBytes!);

    return file.path;
  }

  // ==========================================
  // EXPORTACIÓN A WORD (.docx) VIA ZIP/XML
  // ==========================================
  static Future<String> exportToWord(List<PuntoInspeccion> puntos) async {
    // Generar XML para document.xml de Word
    final StringBuffer bodyContent = StringBuffer();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Título Principal en Word OpenXML
    bodyContent.write('''
      <w:p>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:spacing w:after="240"/>
        </w:pPr>
        <w:r>
          <w:rPr>
            <w:b/>
            <w:sz w:val="32"/>
            <w:color w:val="00695C"/>
          </w:rPr>
          <w:t>REPORTE GENERAL DE INSPECCIÓN DE RUTA</w:t>
        </w:r>
      </w:p>
      <w:p>
        <w:pPr>
          <w:jc w:val="center"/>
          <w:spacing w:after="360"/>
        </w:pPr>
        <w:r>
          <w:rPr>
            <w:i/>
            <w:sz w:val="20"/>
            <w:color w:val="555555"/>
          </w:rPr>
          <w:t>Municipio: $municipioDefault, Estado: $estadoDefault (Generado 100% Offline)</w:t>
        </w:r>
      </w:p>
    ''');

    // Tabla de resumen de inspección
    int inspeccionados = puntos.where((p) => p.estaInspeccionado).length;
    int pendientes = puntos.length - inspeccionados;

    bodyContent.write('''
      <w:p><w:r><w:rPr><w:b/><w:sz w:val="24"/></w:rPr><w:t>Resumen del Estado de Ruta</w:t></w:r></w:p>
      <w:tbl>
        <w:tblPr>
          <w:tblW w:w="5000" w:type="pct"/>
          <w:tblBorders>
            <w:top w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
            <w:bottom w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
            <w:left w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
            <w:right w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
            <w:insideH w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
            <w:insideV w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>
          </w:tblBorders>
        </w:tblPr>
        <w:tr>
          <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Puntos Totales</w:t></w:r></w:p></w:tc>
          <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Puntos Inspeccionados</w:t></w:r></w:p></w:tc>
          <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Puntos Pendientes</w:t></w:r></w:p></w:tc>
        </w:tr>
        <w:tr>
          <w:tc><w:p><w:r><w:t>${puntos.length}</w:t></w:r></w:p></w:tc>
          <w:tc><w:p><w:r><w:t>$inspeccionados</w:t></w:r></w:p></w:tc>
          <w:tc><w:p><w:r><w:t>$pendientes</w:t></w:r></w:p></w:tc>
        </w:tr>
      </w:tbl>
      <w:p><w:pPr><w:spacing w:before="240" w:after="240"/></w:pPr></w:p>
    ''');

    // Añadir datos de cada punto
    for (final punto in puntos) {
      final String estadoText = punto.estaInspeccionado
          ? "INSPECCIONADO"
          : "PENDIENTE";
      final String colorEstado = punto.estaInspeccionado ? "2E7D32" : "C62828";

      bodyContent.write('''
        <w:p>
          <w:pPr>
            <w:spacing w:before="240" w:after="120"/>
            <w:keepNext/>
          </w:pPr>
          <w:r>
            <w:rPr>
              <w:b/>
              <w:sz w:val="24"/>
              <w:color w:val="00695C"/>
            </w:rPr>
            <w:t>${punto.id}: ${punto.nombre} - </w:t>
          </w:r>
          <w:r>
            <w:rPr>
              <w:b/>
              <w:sz w:val="20"/>
              <w:color w:val="$colorEstado"/>
            </w:rPr>
            <w:t>$estadoText</w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:r>
            <w:rPr><w:sz w:val="18"/><w:color w:val="666666"/></w:rPr>
            <w:t>Coordenadas: Lat ${punto.lat.toStringAsFixed(6)}, Lon ${punto.lon.toStringAsFixed(6)} | Orden de Ruta: #${punto.orden}</w:t>
          </w:r>
        </w:p>
      ''');

      if (punto.estaInspeccionado) {
        bodyContent.write('''
          <w:tbl>
            <w:tblPr>
              <w:tblW w:w="5000" w:type="pct"/>
              <w:tblBorders>
                <w:top w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
                <w:bottom w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
                <w:left w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
                <w:right w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
                <w:insideH w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
                <w:insideV w:val="single" w:sz="4" w:space="0" w:color="E0E0E0"/>
              </w:tblBorders>
            </w:tblPr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Técnico Responsable</w:t></w:r></w:p></w:tc>
              <w:tc><w:p><w:r><w:t>${punto.tecnicoResponsable} (C.I: ${punto.cedula})</w:t></w:r></w:p></w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Cámaras</w:t></w:r></w:p></w:tc>
              <w:tc><w:p><w:r><w:t>Cantidad: ${punto.cantidadCamaras} | Estado: ${punto.estadoCamaras}</w:t></w:r></w:p></w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Estado del Lugar</w:t></w:r></w:p></w:tc>
              <w:tc><w:p><w:r><w:t>${punto.estadoLugar}</w:t></w:r></w:p></w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Infraestructura</w:t></w:r></w:p></w:tc>
              <w:tc>
                <w:p><w:r><w:t>¿Luz Eléctrica?: ${punto.hayLuzElectrica == true ? "Sí" : "No"}</w:t></w:r></w:p>
                <w:p><w:r><w:t>Conexión: ${punto.tiposConexion.isEmpty ? "Ninguna" : punto.tiposConexion.join(", ")}</w:t></w:r></w:p>
                <w:p><w:r><w:t>Contacto: ${punto.empresaContactar ?? "N/A"}</w:t></w:r></w:p>
                <w:p><w:r><w:t>Permisos: ${punto.permisosTramitar ?? "Ninguno"}</w:t></w:r></w:p>
              </w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Riesgos del Entorno</w:t></w:r></w:p></w:tc>
              <w:tc><w:p><w:r><w:t>${punto.entornoRiesgos.isEmpty ? "Sin riesgos" : punto.entornoRiesgos.join(", ")}</w:t></w:r></w:p></w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Mantenimiento</w:t></w:r></w:p></w:tc>
              <w:tc>
                <w:p><w:r><w:t>¿Se realizó?: ${punto.seRealizoMantenimiento == true ? "Sí" : "No"}</w:t></w:r></w:p>
                <w:p><w:r><w:t>Fecha: ${punto.fechaMantenimiento != null ? dateFormat.format(punto.fechaMantenimiento!) : "N/A"}</w:t></w:r></w:p>
                <w:p><w:r><w:t>Detalle: ${punto.detalleMantenimiento ?? "N/A"}</w:t></w:r></w:p>
              </w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Clasificación / Observaciones</w:t></w:r></w:p></w:tc>
              <w:tc>
                <w:p><w:r><w:rPr><w:b/></w:rPr><w:t>${punto.clasificacionFinal}</w:t></w:r></w:p>
                <w:p><w:r><w:t>${punto.observacionesGenerales ?? "Sin observaciones"}</w:t></w:r></w:p>
              </w:tc>
            </w:tr>
            <w:tr>
              <w:tc><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Fotos adjuntadas</w:t></w:r></w:p></w:tc>
              <w:tc><w:p><w:r><w:t>${punto.fotosPaths.length} fotos guardadas localmente en el dispositivo.</w:t></w:r></w:p></w:tc>
            </w:tr>
          </w:tbl>
        ''');
      } else {
        bodyContent.write('''
          <w:p>
            <w:pPr><w:spacing w:after="120"/></w:pPr>
            <w:r>
              <w:rPr><w:i/><w:color w:val="888888"/></w:rPr>
              <w:t>Punto pendiente de inspección. Rellene el checklist en la aplicación.</w:t>
            </w:r>
          </w:p>
        ''');
      }
      bodyContent.write(
        '<w:p><w:pPr><w:spacing w:before="120" w:after="120"/></w:pPr></w:p>',
      );
    }

    // Estructuras de archivos XML estándar para generar un .docx básico
    const String contentTypesXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>';

    const String relsXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';

    final String documentXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>'
        '${bodyContent.toString()}'
        '<w:sectPr>'
        '<w:pgSz w:w="12240" w:h="15840"/>' // Tamaño Carta en dxa (1 dxa = 1/20 pt)
        '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720" w:gutter="0"/>'
        '</w:sectPr>'
        '</w:body>'
        '</w:document>';

    // Crear el archivo ZIP empaquetado en memoria
    final Archive archive = Archive();

    // Añadir archivos requeridos por el estándar OpenXML (.docx)
    archive.addFile(
      ArchiveFile(
        '[Content_Types].xml',
        contentTypesXml.length,
        utf8.encode(contentTypesXml),
      ),
    );
    archive.addFile(
      ArchiveFile('_rels/.rels', relsXml.length, utf8.encode(relsXml)),
    );
    archive.addFile(
      ArchiveFile(
        'word/document.xml',
        documentXml.length,
        utf8.encode(documentXml),
      ),
    );

    // Codificar a bytes ZIP (.docx)
    final ZipEncoder encoder = ZipEncoder();
    final List<int>? docxBytes = encoder.encode(archive);

    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/Reporte_Inspeccion_Aristides_Bastidas.docx',
    );
    await file.writeAsBytes(docxBytes!);

    return file.path;
  }
}
