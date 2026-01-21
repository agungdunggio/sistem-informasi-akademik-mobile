class Siswa {
  final String nis;
  final String nama;
  final String alamat;

  Siswa({
    required this.nis,
    required this.nama,
    required this.alamat,
  });

  Map<String, dynamic> toMap() {
    return {
      'NIS': nis,
      'Nama': nama,
      'Alamat': alamat,
    };
  }

  factory Siswa.fromMap(Map<String, dynamic> map) {
    return Siswa(
      nis: map['NIS'] as String,
      nama: map['Nama'] as String,
      alamat: map['Alamat'] as String,
    );
  }

  Siswa copyWith({
    String? nis,
    String? nama,
    String? alamat,
  }) {
    return Siswa(
      nis: nis ?? this.nis,
      nama: nama ?? this.nama,
      alamat: alamat ?? this.alamat,
    );
  }

  @override
  String toString() => 'Siswa(nis: $nis, nama: $nama, alamat: $alamat)';
}
