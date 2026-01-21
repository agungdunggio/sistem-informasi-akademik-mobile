class Peserta {
  final int? idPesertaUjian;
  final int idUjian;
  final String peserta;
  final int nilai;

  final String? namaSiswa;
  final String? namaUjian;
  final String? namaMatpel;
  final int? kkm;

  Peserta({
    this.idPesertaUjian,
    required this.idUjian,
    required this.peserta,
    required this.nilai,
    this.namaSiswa,
    this.namaUjian,
    this.namaMatpel,
    this.kkm,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idPesertaUjian != null) 'ID_PESERTA_UJIAN': idPesertaUjian,
      'ID_UJIAN': idUjian,
      'PESERTA': peserta,
      'nilai': nilai,
    };
  }

  factory Peserta.fromMap(Map<String, dynamic> map) {
    return Peserta(
      idPesertaUjian: map['ID_PESERTA_UJIAN'] as int?,
      idUjian: map['ID_UJIAN'] as int,
      peserta: map['PESERTA'] as String,
      nilai: map['nilai'] as int,
      namaSiswa: map['Nama'] as String?,
      namaUjian: map['NAMA_UJIAN'] as String?,
      namaMatpel: map['Nama_Matpel'] as String?,
      kkm: map['kkm'] as int?,
    );
  }

  Peserta copyWith({
    int? idPesertaUjian,
    int? idUjian,
    String? peserta,
    int? nilai,
    String? namaSiswa,
    String? namaUjian,
    String? namaMatpel,
    int? kkm,
  }) {
    return Peserta(
      idPesertaUjian: idPesertaUjian ?? this.idPesertaUjian,
      idUjian: idUjian ?? this.idUjian,
      peserta: peserta ?? this.peserta,
      nilai: nilai ?? this.nilai,
      namaSiswa: namaSiswa ?? this.namaSiswa,
      namaUjian: namaUjian ?? this.namaUjian,
      namaMatpel: namaMatpel ?? this.namaMatpel,
      kkm: kkm ?? this.kkm,
    );
  }

  bool get isLulus => kkm != null && nilai >= kkm!;

  @override
  String toString() => 'Peserta(idPesertaUjian: $idPesertaUjian, idUjian: $idUjian, peserta: $peserta, nilai: $nilai)';
}
