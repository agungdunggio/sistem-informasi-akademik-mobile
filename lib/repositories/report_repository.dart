import '../core/exceptions/app_exception.dart';
import '../core/result/result.dart';
import '../database/database_helper.dart';

class ReportRepository {
  final DatabaseHelper _dbHelper;

  ReportRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Result<Map<String, int>>> getStatistics() async {
    try {
      final result = await _dbHelper.getStatistics();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Map<String, dynamic>>>> getUjianWithParticipantCount() async {
    try {
      final result = await _dbHelper.getUjianWithParticipantCount();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<int>> countStudentsPassedAllExams() async {
    try {
      final result = await _dbHelper.countStudentsPassedAllExams();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Map<String, dynamic>>>> getStudentsPassedAllExams() async {
    try {
      final result = await _dbHelper.getStudentsPassedAllExams();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }

  Future<Result<List<Map<String, dynamic>>>> getStudentsFailedExams() async {
    try {
      final result = await _dbHelper.getStudentsFailedExams();
      return Success(result);
    } catch (e) {
      return Failure(DatabaseException.fromError(e));
    }
  }
}
