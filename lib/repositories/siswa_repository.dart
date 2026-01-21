import '../core/exceptions/app_exception.dart';
import '../core/result/result.dart';
import '../database/database_helper.dart';
import '../models/siswa.dart';

class SiswaRepository {
  final DatabaseHelper _dbHelper;

  SiswaRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Result<int>> insert(Siswa siswa) async {
    try {
      final result = await _dbHelper.insertSiswa(siswa);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Siswa>>> getAll() async {
    try {
      final result = await _dbHelper.getAllSiswa();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<Siswa?>> getByNis(String nis) async {
    try {
      final result = await _dbHelper.getSiswaByNis(nis);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> update(Siswa siswa) async {
    try {
      final result = await _dbHelper.updateSiswa(siswa);
      if (result == 0) {
        return Failure(NotFoundException(
          'Siswa tidak ditemukan',
          details: 'Data siswa dengan NIS ${siswa.nis} tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> delete(String nis) async {
    try {
      final result = await _dbHelper.deleteSiswa(nis);
      if (result == 0) {
        return Failure(NotFoundException(
          'Siswa tidak ditemukan',
          details: 'Data siswa dengan NIS $nis tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Siswa>>> getSiswaNotInUjian(int idUjian) async {
    try {
      final result = await _dbHelper.getSiswaNotInUjian(idUjian);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }
}
