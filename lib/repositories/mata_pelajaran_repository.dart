import '../core/exceptions/app_exception.dart';
import '../core/result/result.dart';
import '../database/database_helper.dart';
import '../models/mata_pelajaran.dart';

class MataPelajaranRepository {
  final DatabaseHelper _dbHelper;

  MataPelajaranRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Result<int>> insert(MataPelajaran matpel) async {
    try {
      final result = await _dbHelper.insertMataPelajaran(matpel);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<MataPelajaran>>> getAll() async {
    try {
      final result = await _dbHelper.getAllMataPelajaran();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<MataPelajaran?>> getById(int id) async {
    try {
      final result = await _dbHelper.getMataPelajaranById(id);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> update(MataPelajaran matpel) async {
    try {
      final result = await _dbHelper.updateMataPelajaran(matpel);
      if (result == 0) {
        return Failure(NotFoundException(
          'Mata pelajaran tidak ditemukan',
          details: 'Data mata pelajaran dengan ID ${matpel.idMatpel} tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> delete(int id) async {
    try {
      final result = await _dbHelper.deleteMataPelajaran(id);
      if (result == 0) {
        return Failure(NotFoundException(
          'Mata pelajaran tidak ditemukan',
          details: 'Data mata pelajaran dengan ID $id tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }
}
