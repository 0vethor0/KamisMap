import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/punto_inspeccion.dart';
import '../data/ruta_aristides.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inspecciones.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE inspecciones (
        id TEXT PRIMARY KEY,
        nombre TEXT,
        lat REAL,
        lon REAL,
        orden INTEGER,
        tecnicoResponsable TEXT,
        cedula TEXT,
        cantidadCamaras INTEGER,
        estadoCamaras TEXT,
        estadoLugar TEXT,
        hayLuzElectrica INTEGER,
        tiposConexion TEXT,
        empresaContactar TEXT,
        permisosTramitar TEXT,
        entornoRiesgos TEXT,
        seRealizoMantenimiento INTEGER,
        fechaMantenimiento TEXT,
        detalleMantenimiento TEXT,
        clasificacionFinal TEXT,
        observacionesGenerales TEXT,
        fotosPaths TEXT
      )
    ''');
  }

  // Inserta o reemplaza los datos de inspección de un punto
  Future<int> savePunto(PuntoInspeccion punto) async {
    final db = await instance.database;
    return await db.insert(
      'inspecciones',
      punto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtiene un punto específico por ID
  Future<PuntoInspeccion?> getPunto(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'inspecciones',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return PuntoInspeccion.fromMap(maps.first);
    }
    return null;
  }

  // Obtiene la lista unificada (10 puntos). Si un punto ya se inspeccionó y está en la base de datos,
  // carga sus datos SQLite; de lo contrario, carga sus datos estáticos por defecto de la ruta.
  Future<List<PuntoInspeccion>> getMergedPuntos() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('inspecciones');

    // Mapea los resultados guardados por su ID
    final Map<String, PuntoInspeccion> dbMap = {
      for (var m in maps) m['id'] as String: PuntoInspeccion.fromMap(m),
    };

    // Une los datos estáticos con los guardados en la BD
    return puntosRuta.map((staticPunto) {
      return dbMap[staticPunto.id] ?? staticPunto;
    }).toList();
  }

  // Limpia todos los datos guardados en la base de datos (resetea el checklist)
  Future<int> clearAllData() async {
    final db = await instance.database;
    return await db.delete('inspecciones');
  }

  // Cierra la base de datos
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
