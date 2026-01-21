import '../core/exceptions/app_exception.dart';
import '../core/result/result.dart';
import '../database/database_helper.dart';
import '../models/ujian.dart';

class UjianRepository {
  final DatabaseHelper _dbHelper;

  UjianRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Result<int>> insert(Ujian ujian) async {
    try {
      final result = await _dbHelper.insertUjian(ujian);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Ujian>>> getAll() async {
    try {
      final result = await _dbHelper.getAllUjian();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<Ujian?>> getById(int id) async {
    try {
      final result = await _dbHelper.getUjianById(id);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> update(Ujian ujian) async {
    try {
      final result = await _dbHelper.updateUjian(ujian);
      if (result == 0) {
        return Failure(NotFoundException(
          'Ujian tidak ditemukan',
          details: 'Data ujian dengan ID ${ujian.idUjian} tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> delete(int id) async {
    try {
      final result = await _dbHelper.deleteUjian(id);
      if (result == 0) {
        return Failure(NotFoundException(
          'Ujian tidak ditemukan',
          details: 'Data ujian dengan ID $id tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Ujian>>> getOrderedByDate() async {
    try {
      final result = await _dbHelper.getUjianOrderedByDate();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }
}
