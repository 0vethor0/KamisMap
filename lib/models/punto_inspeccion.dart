class PuntoInspeccion {
  final String id; // ej: "AB-00", "AB-01"
  final String nombre;
  final double lat;
  final double lon;
  final int orden; // orden en la ruta

  // Formulario de checklist por punto
  String? tecnicoResponsable;
  String? cedula;
  int? cantidadCamaras;
  String? estadoCamaras; // Muy malo, Malo, Aceptable, Excelente, Óptimo
  String? estadoLugar; // Muy malo, Malo, Aceptable, Excelente, Óptimo
  bool? hayLuzElectrica;
  List<String> tiposConexion; // ej: Fibra Óptica, Radioenlace, etc.
  String? empresaContactar;
  String? permisosTramitar;
  List<String> entornoRiesgos; // ej: Vandalismo, Inundación, etc.
  bool? seRealizoMantenimiento;
  DateTime? fechaMantenimiento;
  String? detalleMantenimiento;
  String? clasificacionFinal; // Aprobado, Aprobado con observaciones, Rechazado
  String? observacionesGenerales;
  List<String> fotosPaths; // rutas locales de las imágenes en el disco

  PuntoInspeccion({
    required this.id,
    required this.nombre,
    required this.lat,
    required this.lon,
    required this.orden,
    this.tecnicoResponsable,
    this.cedula,
    this.cantidadCamaras,
    this.estadoCamaras,
    this.estadoLugar,
    this.hayLuzElectrica,
    this.tiposConexion = const [],
    this.empresaContactar,
    this.permisosTramitar,
    this.entornoRiesgos = const [],
    this.seRealizoMantenimiento,
    this.fechaMantenimiento,
    this.detalleMantenimiento,
    this.clasificacionFinal,
    this.observacionesGenerales,
    this.fotosPaths = const [],
  });

  // Copia con nuevos valores (para facilitar la actualización de estado)
  PuntoInspeccion copyWith({
    String? tecnicoResponsable,
    String? cedula,
    int? cantidadCamaras,
    String? estadoCamaras,
    String? estadoLugar,
    bool? hayLuzElectrica,
    List<String>? tiposConexion,
    String? empresaContactar,
    String? permisosTramitar,
    List<String>? entornoRiesgos,
    bool? seRealizoMantenimiento,
    DateTime? fechaMantenimiento,
    String? detalleMantenimiento,
    String? clasificacionFinal,
    String? observacionesGenerales,
    List<String>? fotosPaths,
  }) {
    return PuntoInspeccion(
      id: id,
      nombre: nombre,
      lat: lat,
      lon: lon,
      orden: orden,
      tecnicoResponsable: tecnicoResponsable ?? this.tecnicoResponsable,
      cedula: cedula ?? this.cedula,
      cantidadCamaras: cantidadCamaras ?? this.cantidadCamaras,
      estadoCamaras: estadoCamaras ?? this.estadoCamaras,
      estadoLugar: estadoLugar ?? this.estadoLugar,
      hayLuzElectrica: hayLuzElectrica ?? this.hayLuzElectrica,
      tiposConexion: tiposConexion ?? this.tiposConexion,
      empresaContactar: empresaContactar ?? this.empresaContactar,
      permisosTramitar: permisosTramitar ?? this.permisosTramitar,
      entornoRiesgos: entornoRiesgos ?? this.entornoRiesgos,
      seRealizoMantenimiento:
          seRealizoMantenimiento ?? this.seRealizoMantenimiento,
      fechaMantenimiento: fechaMantenimiento ?? this.fechaMantenimiento,
      detalleMantenimiento: detalleMantenimiento ?? this.detalleMantenimiento,
      clasificacionFinal: clasificacionFinal ?? this.clasificacionFinal,
      observacionesGenerales:
          observacionesGenerales ?? this.observacionesGenerales,
      fotosPaths: fotosPaths ?? this.fotosPaths,
    );
  }

  // Convierte el objeto a un mapa para SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'lat': lat,
      'lon': lon,
      'orden': orden,
      'tecnicoResponsable': tecnicoResponsable,
      'cedula': cedula,
      'cantidadCamaras': cantidadCamaras,
      'estadoCamaras': estadoCamaras,
      'estadoLugar': estadoLugar,
      'hayLuzElectrica': hayLuzElectrica == null
          ? null
          : (hayLuzElectrica! ? 1 : 0),
      'tiposConexion': tiposConexion.join(','),
      'empresaContactar': empresaContactar,
      'permisosTramitar': permisosTramitar,
      'entornoRiesgos': entornoRiesgos.join(','),
      'seRealizoMantenimiento': seRealizoMantenimiento == null
          ? null
          : (seRealizoMantenimiento! ? 1 : 0),
      'fechaMantenimiento': fechaMantenimiento?.toIso8601String(),
      'detalleMantenimiento': detalleMantenimiento,
      'clasificacionFinal': clasificacionFinal,
      'observacionesGenerales': observacionesGenerales,
      'fotosPaths': fotosPaths.join(','),
    };
  }

  // Crea un objeto PuntoInspeccion a partir de un mapa de SQLite
  factory PuntoInspeccion.fromMap(Map<String, dynamic> map) {
    return PuntoInspeccion(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      lat: (map['lat'] as num).toDouble(),
      lon: (map['lon'] as num).toDouble(),
      orden: map['orden'] as int,
      tecnicoResponsable: map['tecnicoResponsable'] as String?,
      cedula: map['cedula'] as String?,
      cantidadCamaras: map['cantidadCamaras'] as int?,
      estadoCamaras: map['estadoCamaras'] as String?,
      estadoLugar: map['estadoLugar'] as String?,
      hayLuzElectrica: map['hayLuzElectrica'] == null
          ? null
          : (map['hayLuzElectrica'] == 1),
      tiposConexion: _splitString(map['tiposConexion'] as String?),
      empresaContactar: map['empresaContactar'] as String?,
      permisosTramitar: map['permisosTramitar'] as String?,
      entornoRiesgos: _splitString(map['entornoRiesgos'] as String?),
      seRealizoMantenimiento: map['seRealizoMantenimiento'] == null
          ? null
          : (map['seRealizoMantenimiento'] == 1),
      fechaMantenimiento: map['fechaMantenimiento'] == null
          ? null
          : DateTime.tryParse(map['fechaMantenimiento'] as String),
      detalleMantenimiento: map['detalleMantenimiento'] as String?,
      clasificacionFinal: map['clasificacionFinal'] as String?,
      observacionesGenerales: map['observacionesGenerales'] as String?,
      fotosPaths: _splitString(map['fotosPaths'] as String?),
    );
  }

  // Utilidad para separar cadenas CSV evitando elementos vacíos
  static List<String> _splitString(String? val) {
    if (val == null || val.trim().isEmpty) return [];
    return val
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  // Verifica si el punto ha sido inspeccionado (tiene datos básicos guardados)
  bool get estaInspeccionado {
    return tecnicoResponsable != null && tecnicoResponsable!.isNotEmpty;
  }
}
