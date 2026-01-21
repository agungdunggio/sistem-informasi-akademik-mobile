import '../core/exceptions/app_exception.dart';
import '../core/result/result.dart';
import '../database/database_helper.dart';
import '../models/peserta.dart';

class PesertaRepository {
  final DatabaseHelper _dbHelper;

  PesertaRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Result<int>> insert(Peserta peserta) async {
    try {
      final result = await _dbHelper.insertPeserta(peserta);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Peserta>>> getByUjian(int idUjian) async {
    try {
      final result = await _dbHelper.getPesertaByUjian(idUjian);
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> update(Peserta peserta) async {
    try {
      final result = await _dbHelper.updatePeserta(peserta);
      if (result == 0) {
        return Failure(NotFoundException(
          'Peserta tidak ditemukan',
          details: 'Data peserta dengan ID ${peserta.idPesertaUjian} tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> delete(int id) async {
    try {
      final result = await _dbHelper.deletePeserta(id);
      if (result == 0) {
        return Failure(NotFoundException(
          'Peserta tidak ditemukan',
          details: 'Data peserta dengan ID $id tidak ada di database',
        ));
      }
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }
}
