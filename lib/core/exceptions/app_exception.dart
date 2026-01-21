abstract class AppException implements Exception {
  final String message;
  final String? details;
  final dynamic originalError;

  AppException(this.message, {this.details, this.originalError});

  @override
  String toString() => message;
}


class DatabaseException extends AppException {
  DatabaseException(super.message, {super.details, super.originalError});

  factory DatabaseException.fromError(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('unique constraint') || 
        errorString.contains('primary key') ||
        errorString.contains('already exists')) {
      return DatabaseException(
        'Data sudah ada di database',
        details: 'Data dengan ID yang sama sudah terdaftar',
        originalError: error,
      );
    }

    if (errorString.contains('foreign key constraint')) {
      return DatabaseException(
        'Tidak dapat menghapus data',
        details: 'Data ini masih digunakan oleh data lain',
        originalError: error,
      );
    }

    if (errorString.contains('not null constraint')) {
      return DatabaseException(
        'Data tidak lengkap',
        details: 'Pastikan semua field yang wajib sudah diisi',
        originalError: error,
      );
    }

    if (errorString.contains('no such table')) {
      return DatabaseException(
        'Tabel tidak ditemukan',
        details: 'Database mungkin rusak, coba install ulang aplikasi',
        originalError: error,
      );
    }

    if (errorString.contains('database is locked')) {
      return DatabaseException(
        'Database sedang sibuk',
        details: 'Silakan coba lagi dalam beberapa saat',
        originalError: error,
      );
    }

    if (errorString.contains('disk') || errorString.contains('storage')) {
      return DatabaseException(
        'Penyimpanan penuh',
        details: 'Hapus beberapa file untuk melanjutkan',
        originalError: error,
      );
    }

    return DatabaseException(
      'Terjadi kesalahan database',
      details: 'Silakan coba lagi atau restart aplikasi',
      originalError: error,
    );
  }
}

class NotFoundException extends AppException {
  NotFoundException(super.message, {super.details, super.originalError});
}

class ValidationException extends AppException {
  ValidationException(super.message, {super.details, super.originalError});
}

class OperationException extends AppException {
  OperationException(super.message, {super.details, super.originalError});
}
