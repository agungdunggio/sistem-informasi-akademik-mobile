import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/siswa.dart';
import '../models/mata_pelajaran.dart';
import '../models/ujian.dart';
import '../models/peserta.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('akademik.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // Table SISWA
    await db.execute('''
      CREATE TABLE SISWA (
        NIS TEXT PRIMARY KEY,
        Nama TEXT NOT NULL,
        Alamat TEXT NOT NULL
      )
    ''');

    // Table MATA_PELAJARAN
    await db.execute('''
      CREATE TABLE MATA_PELAJARAN (
        ID_MATPEL INTEGER PRIMARY KEY AUTOINCREMENT,
        Nama_Matpel TEXT NOT NULL
      )
    ''');

    // Table UJIAN
    await db.execute('''
      CREATE TABLE UJIAN (
        ID_UJIAN INTEGER PRIMARY KEY AUTOINCREMENT,
        NAMA_UJIAN TEXT NOT NULL,
        ID_MATPEL INTEGER NOT NULL,
        TANGGAL TEXT NOT NULL,
        kkm INTEGER NOT NULL,
        FOREIGN KEY (ID_MATPEL) REFERENCES MATA_PELAJARAN (ID_MATPEL) ON DELETE CASCADE
      )
    ''');

    // Table PESERTA
    await db.execute('''
      CREATE TABLE PESERTA (
        ID_PESERTA_UJIAN INTEGER PRIMARY KEY AUTOINCREMENT,
        ID_UJIAN INTEGER NOT NULL,
        PESERTA TEXT NOT NULL,
        nilai INTEGER NOT NULL,
        FOREIGN KEY (ID_UJIAN) REFERENCES UJIAN (ID_UJIAN) ON DELETE CASCADE,
        FOREIGN KEY (PESERTA) REFERENCES SISWA (NIS) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== STATISTICS ====================

  Future<Map<String, int>> getStatistics() async {
    final db = await database;
    
    final siswaCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM SISWA'),
    ) ?? 0;
    
    final matpelCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM MATA_PELAJARAN'),
    ) ?? 0;
    
    final ujianCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM UJIAN'),
    ) ?? 0;
    
    final pesertaCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM PESERTA'),
    ) ?? 0;

    final lulusCount = Sqflite.firstIntValue(
      await db.rawQuery('''
        SELECT COUNT(*) FROM PESERTA P
        JOIN UJIAN U ON P.ID_UJIAN = U.ID_UJIAN
        WHERE P.nilai >= U.kkm
      '''),
    ) ?? 0;

    final tidakLulusCount = Sqflite.firstIntValue(
      await db.rawQuery('''
        SELECT COUNT(*) FROM PESERTA P
        JOIN UJIAN U ON P.ID_UJIAN = U.ID_UJIAN
        WHERE P.nilai < U.kkm
      '''),
    ) ?? 0;

    return {
      'siswa': siswaCount,
      'matpel': matpelCount,
      'ujian': ujianCount,
      'peserta': pesertaCount,
      'lulus': lulusCount,
      'tidak_lulus': tidakLulusCount,
    };
  }

  // ==================== SISWA CRUD ====================

  Future<int> insertSiswa(Siswa siswa) async {
    final db = await database;
    return await db.insert('SISWA', siswa.toMap());
  }

  Future<List<Siswa>> getAllSiswa() async {
    final db = await database;
    final result = await db.query('SISWA', orderBy: 'Nama ASC');
    return result.map((map) => Siswa.fromMap(map)).toList();
  }

  Future<Siswa?> getSiswaByNis(String nis) async {
    final db = await database;
    final result = await db.query(
      'SISWA',
      where: 'NIS = ?',
      whereArgs: [nis],
    );
    if (result.isEmpty) return null;
    return Siswa.fromMap(result.first);
  }

  Future<int> updateSiswa(Siswa siswa) async {
    final db = await database;
    return await db.update(
      'SISWA',
      siswa.toMap(),
      where: 'NIS = ?',
      whereArgs: [siswa.nis],
    );
  }

  Future<int> deleteSiswa(String nis) async {
    final db = await database;
    return await db.delete(
      'SISWA',
      where: 'NIS = ?',
      whereArgs: [nis],
    );
  }

  // ==================== MATA PELAJARAN CRUD ====================

  Future<int> insertMataPelajaran(MataPelajaran matpel) async {
    final db = await database;
    return await db.insert('MATA_PELAJARAN', matpel.toMap());
  }

  Future<List<MataPelajaran>> getAllMataPelajaran() async {
    final db = await database;
    final result = await db.query('MATA_PELAJARAN', orderBy: 'Nama_Matpel ASC');
    return result.map((map) => MataPelajaran.fromMap(map)).toList();
  }

  Future<MataPelajaran?> getMataPelajaranById(int id) async {
    final db = await database;
    final result = await db.query(
      'MATA_PELAJARAN',
      where: 'ID_MATPEL = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return MataPelajaran.fromMap(result.first);
  }

  Future<int> updateMataPelajaran(MataPelajaran matpel) async {
    final db = await database;
    return await db.update(
      'MATA_PELAJARAN',
      matpel.toMap(),
      where: 'ID_MATPEL = ?',
      whereArgs: [matpel.idMatpel],
    );
  }

  Future<int> deleteMataPelajaran(int id) async {
    final db = await database;
    return await db.delete(
      'MATA_PELAJARAN',
      where: 'ID_MATPEL = ?',
      whereArgs: [id],
    );
  }

  // ==================== UJIAN CRUD ====================

  Future<int> insertUjian(Ujian ujian) async {
    final db = await database;
    return await db.insert('UJIAN', ujian.toMap());
  }

  Future<List<Ujian>> getAllUjian() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT U.*, M.Nama_Matpel 
      FROM UJIAN U 
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL 
      ORDER BY U.TANGGAL DESC
    ''');
    return result.map((map) => Ujian.fromMap(map)).toList();
  }

  Future<Ujian?> getUjianById(int id) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT U.*, M.Nama_Matpel 
      FROM UJIAN U 
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL 
      WHERE U.ID_UJIAN = ?
    ''', [id]);
    if (result.isEmpty) return null;
    return Ujian.fromMap(result.first);
  }

  Future<int> updateUjian(Ujian ujian) async {
    final db = await database;
    return await db.update(
      'UJIAN',
      ujian.toMap(),
      where: 'ID_UJIAN = ?',
      whereArgs: [ujian.idUjian],
    );
  }

  Future<int> deleteUjian(int id) async {
    final db = await database;
    return await db.delete(
      'UJIAN',
      where: 'ID_UJIAN = ?',
      whereArgs: [id],
    );
  }

  // ==================== PESERTA/NILAI CRUD ====================

  Future<int> insertPeserta(Peserta peserta) async {
    final db = await database;
    return await db.insert('PESERTA', peserta.toMap());
  }

  Future<List<Peserta>> getPesertaByUjian(int idUjian) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT P.*, S.Nama, U.NAMA_UJIAN, M.Nama_Matpel, U.kkm
      FROM PESERTA P
      JOIN SISWA S ON P.PESERTA = S.NIS
      JOIN UJIAN U ON P.ID_UJIAN = U.ID_UJIAN
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL
      WHERE P.ID_UJIAN = ?
      ORDER BY S.Nama ASC
    ''', [idUjian]);
    return result.map((map) => Peserta.fromMap(map)).toList();
  }

  Future<int> updatePeserta(Peserta peserta) async {
    final db = await database;
    return await db.update(
      'PESERTA',
      peserta.toMap(),
      where: 'ID_PESERTA_UJIAN = ?',
      whereArgs: [peserta.idPesertaUjian],
    );
  }

  Future<int> deletePeserta(int id) async {
    final db = await database;
    return await db.delete(
      'PESERTA',
      where: 'ID_PESERTA_UJIAN = ?',
      whereArgs: [id],
    );
  }

  // ==================== REPORT QUERIES ====================

  Future<List<Ujian>> getUjianOrderedByDate() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT U.*, M.Nama_Matpel 
      FROM UJIAN U 
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL 
      ORDER BY U.TANGGAL ASC
    ''');
    return result.map((map) => Ujian.fromMap(map)).toList();
  }

  Future<List<Map<String, dynamic>>> getUjianWithParticipantCount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        U.ID_UJIAN,
        U.NAMA_UJIAN,
        M.Nama_Matpel,
        U.TANGGAL,
        U.kkm,
        COUNT(P.ID_PESERTA_UJIAN) as total_peserta
      FROM UJIAN U
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL
      LEFT JOIN PESERTA P ON U.ID_UJIAN = P.ID_UJIAN
      GROUP BY U.ID_UJIAN
      ORDER BY U.TANGGAL DESC
    ''');
    return result;
  }

  Future<int> countStudentsPassedAllExams() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(DISTINCT S.NIS) as count
      FROM SISWA S
      WHERE S.NIS IN (
        SELECT P.PESERTA
        FROM PESERTA P
        GROUP BY P.PESERTA
        HAVING COUNT(P.ID_PESERTA_UJIAN) > 0
      )
      AND S.NIS NOT IN (
        SELECT P.PESERTA
        FROM PESERTA P
        JOIN UJIAN U ON P.ID_UJIAN = U.ID_UJIAN
        WHERE P.nilai < U.kkm
      )
    ''');
    return result.first['count'] as int? ?? 0;
  }

  Future<List<Map<String, dynamic>>> getStudentsPassedAllExams() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT S.NIS, S.Nama, S.Alamat, COUNT(P.ID_PESERTA_UJIAN) as total_ujian
      FROM SISWA S
      JOIN PESERTA P ON S.NIS = P.PESERTA
      WHERE S.NIS NOT IN (
        SELECT P2.PESERTA
        FROM PESERTA P2
        JOIN UJIAN U ON P2.ID_UJIAN = U.ID_UJIAN
        WHERE P2.nilai < U.kkm
      )
      GROUP BY S.NIS
      HAVING COUNT(P.ID_PESERTA_UJIAN) > 0
      ORDER BY S.Nama ASC
    ''');
    return result;
  }

  Future<List<Map<String, dynamic>>> getStudentsFailedExams() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        S.NIS,
        S.Nama,
        U.NAMA_UJIAN,
        M.Nama_Matpel,
        P.nilai,
        U.kkm,
        U.TANGGAL
      FROM PESERTA P
      JOIN SISWA S ON P.PESERTA = S.NIS
      JOIN UJIAN U ON P.ID_UJIAN = U.ID_UJIAN
      JOIN MATA_PELAJARAN M ON U.ID_MATPEL = M.ID_MATPEL
      WHERE P.nilai < U.kkm
      ORDER BY S.Nama ASC, U.TANGGAL DESC
    ''');
    return result;
  }

  Future<List<Siswa>> getSiswaNotInUjian(int idUjian) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT S.*
      FROM SISWA S
      WHERE S.NIS NOT IN (
        SELECT P.PESERTA
        FROM PESERTA P
        WHERE P.ID_UJIAN = ?
      )
      ORDER BY S.Nama ASC
    ''', [idUjian]);
    return result.map((map) => Siswa.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
