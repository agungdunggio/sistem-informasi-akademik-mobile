class MataPelajaran {
  final int? idMatpel;
  final String namaMatpel;

  MataPelajaran({
    this.idMatpel,
    required this.namaMatpel,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idMatpel != null) 'ID_MATPEL': idMatpel,
      'Nama_Matpel': namaMatpel,
    };
  }

  factory MataPelajaran.fromMap(Map<String, dynamic> map) {
    return MataPelajaran(
      idMatpel: map['ID_MATPEL'] as int?,
      namaMatpel: map['Nama_Matpel'] as String,
    );
  }

  MataPelajaran copyWith({
    int? idMatpel,
    String? namaMatpel,
  }) {
    return MataPelajaran(
      idMatpel: idMatpel ?? this.idMatpel,
      namaMatpel: namaMatpel ?? this.namaMatpel,
    );
  }

  @override
  String toString() => 'MataPelajaran(idMatpel: $idMatpel, namaMatpel: $namaMatpel)';
}
