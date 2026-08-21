import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/punto_inspeccion.dart';
import '../data/ruta_aristides.dart';
import '../database/database_helper.dart';
import '../widgets/photo_picker_widget.dart';
import '../services/photo_service.dart';

class FormularioScreen extends StatefulWidget {
  final PuntoInspeccion punto;

  const FormularioScreen({super.key, required this.punto});

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();

  // 1. Personal Responsable
  late TextEditingController _tecnicoController;
  late TextEditingController _cedulaController;

  // 2. Cámaras
  late TextEditingController _cantidadCamarasController;
  String _estadoCamaras = 'Aceptable';
  String _estadoLugar = 'Aceptable';

  // 3. Infraestructura
  bool _hayLuzElectrica = false;
  final List<String> _tiposConexionOpciones = [
    'Fibra Óptica',
    'Radioenlace',
    'Satelital',
    'Cobre / DSL',
    'Móvil (4G/5G)',
  ];
  List<String> _tiposConexionSeleccionados = [];
  late TextEditingController _empresaController;
  late TextEditingController _permisosController;

  // 4. Entorno y Riesgos
  final List<String> _riesgosOpciones = [
    'Vandalismo',
    'Humedad alta',
    'Cables expuestos',
    'Árboles cercanos',
    'Falta de resguardo (sol/lluvia)',
    'Inundación',
  ];
  List<String> _riesgosSeleccionados = [];

  // 5. Mantenimiento
  bool _seRealizoMantenimiento = false;
  DateTime? _fechaMantenimiento;
  late TextEditingController _detalleMantenimientoController;

  // 6. Clasificación Final
  String _clasificacionFinal = 'Aprobado';
  late TextEditingController _observacionesController;

  // 7. Fotos
  List<String> _fotosPaths = [];

  final List<String> _calidades = [
    'Muy malo',
    'Malo',
    'Aceptable',
    'Excelente',
    'Óptimo',
  ];
  final List<String> _clasificaciones = [
    'Aprobado',
    'Aprobado con observaciones',
    'Rechazado',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.punto;

    // Inicializar campos con datos existentes (si los hay)
    _tecnicoController = TextEditingController(
      text: p.tecnicoResponsable ?? '',
    );
    _cedulaController = TextEditingController(text: p.cedula ?? '');

    _cantidadCamarasController = TextEditingController(
      text: p.cantidadCamaras?.toString() ?? '0',
    );
    if (p.estadoCamaras != null && _calidades.contains(p.estadoCamaras)) {
      _estadoCamaras = p.estadoCamaras!;
    }
    if (p.estadoLugar != null && _calidades.contains(p.estadoLugar)) {
      _estadoLugar = p.estadoLugar!;
    }

    _hayLuzElectrica = p.hayLuzElectrica ?? false;
    _tiposConexionSeleccionados = List.from(p.tiposConexion);
    _empresaController = TextEditingController(text: p.empresaContactar ?? '');
    _permisosController = TextEditingController(text: p.permisosTramitar ?? '');

    _riesgosSeleccionados = List.from(p.entornoRiesgos);

    _seRealizoMantenimiento = p.seRealizoMantenimiento ?? false;
    _fechaMantenimiento = p.fechaMantenimiento;
    _detalleMantenimientoController = TextEditingController(
      text: p.detalleMantenimiento ?? '',
    );

    if (p.clasificacionFinal != null &&
        _clasificaciones.contains(p.clasificacionFinal)) {
      _clasificacionFinal = p.clasificacionFinal!;
    }
    _observacionesController = TextEditingController(
      text: p.observacionesGenerales ?? '',
    );

    _fotosPaths = List.from(p.fotosPaths);
    _retrieveLostPhotoIfAny();
  }

  @override
  void dispose() {
    _tecnicoController.dispose();
    _cedulaController.dispose();
    _cantidadCamarasController.dispose();
    _empresaController.dispose();
    _permisosController.dispose();
    _detalleMantenimientoController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  // Abre el Selector de Fecha (DatePicker)
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaMantenimiento ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00F2FE),
              onPrimary: Colors.black,
              surface: Color(0xFF151B2D),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _fechaMantenimiento) {
      setState(() {
        _fechaMantenimiento = picked;
      });
    }
  }

  // Guarda la información en la base de datos local SQLite
  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, complete los campos obligatorios'),
        ),
      );
      return;
    }

    final int cantidadCamaras =
        int.tryParse(_cantidadCamarasController.text) ?? 0;

    final puntoActualizado = PuntoInspeccion(
      id: widget.punto.id,
      nombre: widget.punto.nombre,
      lat: widget.punto.lat,
      lon: widget.punto.lon,
      orden: widget.punto.orden,
      tecnicoResponsable: _tecnicoController.text.trim(),
      cedula: _cedulaController.text.trim(),
      cantidadCamaras: cantidadCamaras,
      estadoCamaras: _estadoCamaras,
      estadoLugar: _estadoLugar,
      hayLuzElectrica: _hayLuzElectrica,
      tiposConexion: _tiposConexionSeleccionados,
      empresaContactar: _empresaController.text.trim().isEmpty
          ? null
          : _empresaController.text.trim(),
      permisosTramitar: _permisosController.text.trim().isEmpty
          ? null
          : _permisosController.text.trim(),
      entornoRiesgos: _riesgosSeleccionados,
      seRealizoMantenimiento: _seRealizoMantenimiento,
      fechaMantenimiento: _seRealizoMantenimiento ? _fechaMantenimiento : null,
      detalleMantenimiento: _seRealizoMantenimiento
          ? _detalleMantenimientoController.text.trim()
          : null,
      clasificacionFinal: _clasificacionFinal,
      observacionesGenerales: _observacionesController.text.trim().isEmpty
          ? null
          : _observacionesController.text.trim(),
      fotosPaths: _fotosPaths,
    );

    await DatabaseHelper.instance.savePunto(puntoActualizado);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inspección guardada exitosamente offline'),
        ),
      );
      Navigator.pop(context);
    }
  }

  // Guarda un borrador de la información sin validación estricta y sin cerrar la pantalla
  Future<void> _autoSaveDraft() async {
    final int cantidadCamaras =
        int.tryParse(_cantidadCamarasController.text) ?? 0;

    final puntoActualizado = PuntoInspeccion(
      id: widget.punto.id,
      nombre: widget.punto.nombre,
      lat: widget.punto.lat,
      lon: widget.punto.lon,
      orden: widget.punto.orden,
      tecnicoResponsable: _tecnicoController.text.trim(),
      cedula: _cedulaController.text.trim(),
      cantidadCamaras: cantidadCamaras,
      estadoCamaras: _estadoCamaras,
      estadoLugar: _estadoLugar,
      hayLuzElectrica: _hayLuzElectrica,
      tiposConexion: _tiposConexionSeleccionados,
      empresaContactar: _empresaController.text.trim().isEmpty
          ? null
          : _empresaController.text.trim(),
      permisosTramitar: _permisosController.text.trim().isEmpty
          ? null
          : _permisosController.text.trim(),
      entornoRiesgos: _riesgosSeleccionados,
      seRealizoMantenimiento: _seRealizoMantenimiento,
      fechaMantenimiento: _seRealizoMantenimiento ? _fechaMantenimiento : null,
      detalleMantenimiento: _seRealizoMantenimiento
          ? _detalleMantenimientoController.text.trim()
          : null,
      clasificacionFinal: _clasificacionFinal,
      observacionesGenerales: _observacionesController.text.trim().isEmpty
          ? null
          : _observacionesController.text.trim(),
      fotosPaths: _fotosPaths,
    );

    await DatabaseHelper.instance.savePunto(puntoActualizado);
  }

  Future<void> _retrieveLostPhotoIfAny() async {
    try {
      final response = await ImagePicker().retrieveLostData();
      if (response.isEmpty || response.file == null) return;

      final savedPath = await PhotoService.savePhotoLocally(
        File(response.file!.path),
        widget.punto.id,
      );
      if (savedPath != null && mounted) {
        setState(() => _fotosPaths.add(savedPath));
        await _autoSaveDraft(); // persistir inmediatamente
      }
    } catch (e) {
      debugPrint('No se pudo recuperar foto perdida: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF151B2D),
        title: Text('${widget.punto.id}: Checklist'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_rounded, color: Color(0xFF00F2FE)),
            onPressed: _saveForm,
            tooltip: 'Guardar localmente',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            // Identificador de la zona
            _buildInfoCard(),
            const SizedBox(height: 16),

            // SECCIÓN 1: Personal Responsable
            _buildSectionHeader('1. Personal Responsable'),
            _buildCardContainer([
              // Prellenados obligatorio
              _buildReadOnlyField('Estado', estadoDefault),
              _buildReadOnlyField('Municipio', municipioDefault),
              const SizedBox(height: 12),
              // Inputs editables
              _buildTextField(
                controller: _tecnicoController,
                label: 'Técnico Responsable *',
                hint: 'Nombre completo',
                icon: Icons.person,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Ingrese el técnico responsable'
                    : null,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _cedulaController,
                label: 'Cédula de Identidad *',
                hint: 'C.I. del técnico',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Ingrese la cédula del técnico'
                    : null,
              ),
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 2: Cámaras
            _buildSectionHeader('2. Cámaras de Seguridad'),
            _buildCardContainer([
              _buildTextField(
                controller: _cantidadCamarasController,
                label: 'Cantidad de Cámaras',
                hint: '0',
                icon: Icons.videocam,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                label: 'Estado de las Cámaras',
                value: _estadoCamaras,
                items: _calidades,
                onChanged: (val) => setState(() => _estadoCamaras = val!),
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                label: 'Estado Físico del Lugar / Poste',
                value: _estadoLugar,
                items: _calidades,
                onChanged: (val) => setState(() => _estadoLugar = val!),
              ),
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 3: Infraestructura
            _buildSectionHeader('3. Infraestructura y Redes'),
            _buildCardContainer([
              // Switch de luz
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: const Color(0xFF00F2FE),
                title: const Text(
                  '¿Cuenta con suministro eléctrico?',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                value: _hayLuzElectrica,
                onChanged: (val) => setState(() => _hayLuzElectrica = val),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tipos de Conexión Disponibles:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              // Checkboxes de conexiones
              ..._tiposConexionOpciones.map((opc) {
                final isChecked = _tiposConexionSeleccionados.contains(opc);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFF00F2FE),
                  checkColor: Colors.black,
                  title: Text(
                    opc,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  value: isChecked,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _tiposConexionSeleccionados.add(opc);
                      } else {
                        _tiposConexionSeleccionados.remove(opc);
                      }
                    });
                  },
                );
              }),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _empresaController,
                label: 'Empresa Proveedora a Contactar',
                hint: 'Ej: CANTV, Inter, Netuno',
                icon: Icons.business,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _permisosController,
                label: 'Permisos Pendientes por Tramitar',
                hint: 'Descripción de requerimiento institucional',
                icon: Icons.gavel,
                maxLines: 2,
              ),
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 4: Entorno y Riesgos
            _buildSectionHeader('4. Entorno y Riesgos Ambientales'),
            _buildCardContainer([
              const Text(
                'Seleccione los riesgos presentes:',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ..._riesgosOpciones.map((riesgo) {
                final isChecked = _riesgosSeleccionados.contains(riesgo);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFF00F2FE),
                  checkColor: Colors.black,
                  title: Text(
                    riesgo,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  value: isChecked,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _riesgosSeleccionados.add(riesgo);
                      } else {
                        _riesgosSeleccionados.remove(riesgo);
                      }
                    });
                  },
                );
              }),
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 5: Mantenimiento
            _buildSectionHeader('5. Registro de Mantenimiento'),
            _buildCardContainer([
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: const Color(0xFF00F2FE),
                title: const Text(
                  '¿Se realizó mantenimiento en esta visita?',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                value: _seRealizoMantenimiento,
                onChanged: (val) =>
                    setState(() => _seRealizoMantenimiento = val),
              ),
              if (_seRealizoMantenimiento) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _fechaMantenimiento == null
                            ? 'Seleccione fecha'
                            : 'Fecha: ${DateFormat('dd/MM/yyyy').format(_fechaMantenimiento!)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _selectDate,
                      icon: const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.black,
                      ),
                      label: const Text(
                        'Calendario',
                        style: TextStyle(color: Colors.black),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00F2FE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _detalleMantenimientoController,
                  label: 'Detalles del Mantenimiento',
                  hint: 'Describa el trabajo técnico realizado',
                  icon: Icons.build_circle_outlined,
                  maxLines: 3,
                ),
              ],
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 6: Clasificación Final
            _buildSectionHeader('6. Clasificación Final y Cierre'),
            _buildCardContainer([
              _buildDropdownField(
                label: 'Clasificación Final de Inspección',
                value: _clasificacionFinal,
                items: _clasificaciones,
                onChanged: (val) => setState(() => _clasificacionFinal = val!),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _observacionesController,
                label: 'Observaciones Generales',
                hint: 'Escriba observaciones adicionales...',
                icon: Icons.rate_review_outlined,
                maxLines: 4,
              ),
            ]),
            const SizedBox(height: 20),

            // SECCIÓN 7: Fotos
            _buildSectionHeader('7. Galería de Fotos'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF151B2D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10, width: 0.5),
              ),
              child: PhotoPickerWidget(
                fotosPaths: _fotosPaths,
                puntoId: widget.punto.id,
                onBeforePick: _autoSaveDraft,
                onPhotoAdded: (path) {
                  setState(() {
                    _fotosPaths.add(path);
                  });
                },
                onPhotoDeleted: (path) {
                  setState(() {
                    _fotosPaths.remove(path);
                  });
                },
              ),
            ),
            const SizedBox(height: 32),

            // Botón inferior para guardar
            ElevatedButton(
              onPressed: _saveForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00F2FE),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Guardar Inspección',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Bloque con datos básicos del punto
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151B2D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.punto.id,
                style: const TextStyle(
                  color: Color(0xFF00F2FE),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                'Orden en Ruta: #${widget.punto.orden}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.punto.nombre,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white30,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                'Lat: ${widget.punto.lat.toStringAsFixed(6)}, Lon: ${widget.punto.lon.toStringAsFixed(6)}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF00F2FE),
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildCardContainer(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151B2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white30),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00F2FE)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFF0A0E1A).withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item, style: const TextStyle(color: Colors.white)),
        );
      }).toList(),
      onChanged: onChanged,
      dropdownColor: const Color(0xFF151B2D),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00F2FE)),
        ),
        filled: true,
        fillColor: const Color(0xFF0A0E1A).withValues(alpha: 0.5),
      ),
    );
  }
}
