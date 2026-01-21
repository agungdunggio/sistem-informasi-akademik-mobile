class Ujian {
  final int? idUjian;
  final String namaUjian;
  final int idMatpel;
  final String tanggal;
  final int kkm;

  final String? namaMatpel;

  Ujian({
    this.idUjian,
    required this.namaUjian,
    required this.idMatpel,
    required this.tanggal,
    required this.kkm,
    this.namaMatpel,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idUjian != null) 'ID_UJIAN': idUjian,
      'NAMA_UJIAN': namaUjian,
      'ID_MATPEL': idMatpel,
      'TANGGAL': tanggal,
      'kkm': kkm,
    };
  }

  factory Ujian.fromMap(Map<String, dynamic> map) {
    return Ujian(
      idUjian: map['ID_UJIAN'] as int?,
      namaUjian: map['NAMA_UJIAN'] as String,
      idMatpel: map['ID_MATPEL'] as int,
      tanggal: map['TANGGAL'] as String,
      kkm: map['kkm'] as int,
      namaMatpel: map['Nama_Matpel'] as String?,
    );
  }

  Ujian copyWith({
    int? idUjian,
    String? namaUjian,
    int? idMatpel,
    String? tanggal,
    int? kkm,
    String? namaMatpel,
  }) {
    return Ujian(
      idUjian: idUjian ?? this.idUjian,
      namaUjian: namaUjian ?? this.namaUjian,
      idMatpel: idMatpel ?? this.idMatpel,
      tanggal: tanggal ?? this.tanggal,
      kkm: kkm ?? this.kkm,
      namaMatpel: namaMatpel ?? this.namaMatpel,
    );
  }

  @override
  String toString() => 'Ujian(idUjian: $idUjian, namaUjian: $namaUjian, idMatpel: $idMatpel, tanggal: $tanggal, kkm: $kkm)';
}
