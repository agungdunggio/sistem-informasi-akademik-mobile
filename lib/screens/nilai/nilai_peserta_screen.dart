import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/exceptions/app_exception.dart';
import '../../core/result/result.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/error_handler.dart';
import '../../repositories/siswa_repository.dart';
import '../../repositories/peserta_repository.dart';
import '../../models/ujian.dart';
import '../../models/siswa.dart';
import '../../models/peserta.dart';

class NilaiPesertaScreen extends StatefulWidget {
  final Ujian ujian;

  const NilaiPesertaScreen({super.key, required this.ujian});

  @override
  State<NilaiPesertaScreen> createState() => _NilaiPesertaScreenState();
}

class _NilaiPesertaScreenState extends State<NilaiPesertaScreen> {
  final _pesertaRepository = PesertaRepository();
  final _siswaRepository = SiswaRepository();
  late Future<Result<List<Peserta>>> _pesertaFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _pesertaFuture = _pesertaRepository.getByUjian(widget.ujian.idUjian!);
  }

  void _refresh() {
    setState(() {
      _loadData();
    });
  }

  Future<void> _addPeserta() async {
    final result = await _siswaRepository.getSiswaNotInUjian(widget.ujian.idUjian!);

    if (!mounted) return;

    result.when(
      success: (availableSiswa) async {
        if (availableSiswa.isEmpty) {
          ErrorHandler.showError(
            context,
            OperationException(
              'Tidak dapat menambah peserta',
              details: 'Semua siswa sudah terdaftar di ujian ini',
            ),
          );
          return;
        }

        final selectedSiswa = await showModalBottomSheet<List<Siswa>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => _SelectSiswaBottomSheet(siswaList: availableSiswa),
        );

        if (selectedSiswa != null && selectedSiswa.isNotEmpty) {
          int successCount = 0;
          for (final siswa in selectedSiswa) {
            final insertResult = await _pesertaRepository.insert(
              Peserta(
                idUjian: widget.ujian.idUjian!,
                peserta: siswa.nis,
                nilai: 0,
              ),
            );
            if (insertResult.isSuccess) successCount++;
          }
          _refresh();
          if (mounted) {
            ErrorHandler.showSuccess(context, '$successCount peserta berhasil ditambahkan');
          }
        }
      },
      failure: (exception) {
        ErrorHandler.showError(context, exception);
      },
    );
  }

  Future<void> _editNilai(Peserta peserta) async {
    final controller = TextEditingController(text: peserta.nilai.toString());

    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EditNilaiBottomSheet(
        peserta: peserta,
        kkm: widget.ujian.kkm,
        controller: controller,
      ),
    );

    if (result != null) {
      final updateResult = await _pesertaRepository.update(
        peserta.copyWith(nilai: result),
      );
      if (mounted) {
        updateResult.when(
          success: (_) {
            _refresh();
            ErrorHandler.showSuccess(context, 'Nilai berhasil diupdate');
          },
          failure: (exception) {
            ErrorHandler.showError(context, exception);
          },
        );
      }
    }
  }

  Future<void> _deletePeserta(Peserta peserta) async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _DeleteConfirmBottomSheet(peserta: peserta),
    );

    if (confirm == true) {
      final result = await _pesertaRepository.delete(peserta.idPesertaUjian!);
      if (mounted) {
        result.when(
          success: (_) {
            _refresh();
            ErrorHandler.showSuccess(context, 'Peserta berhasil dihapus');
          },
          failure: (exception) {
            ErrorHandler.showError(context, exception);
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true,
        title: Text(
          'Peserta Ujian',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPeserta,
        backgroundColor: Colors.purple,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Tambah Peserta', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // Header Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.shade400,
                  Colors.purple.shade600,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.assignment, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.ujian.namaUjian,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.ujian.namaMatpel ?? '-',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.grade, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'KKM: ${widget.ujian.kkm}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: FutureBuilder<Result<List<Peserta>>>(
              future: _pesertaFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData) {
                  return ErrorStateWidget(
                    exception: DatabaseException('Gagal memuat data', details: 'Silakan coba lagi'),
                    onRetry: _refresh,
                  );
                }

                return snapshot.data!.when(
                  success: (pesertaList) {
                    if (pesertaList.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: pesertaList.length,
                      itemBuilder: (context, index) {
                        final peserta = pesertaList[index];
                        return _buildPesertaCard(context, peserta);
                      },
                    );
                  },
                  failure: (exception) => ErrorStateWidget(
                    exception: exception,
                    onRetry: _refresh,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.group_outlined, size: 64, color: Colors.purple.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Peserta',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap tombol "Tambah Peserta" untuk menambahkan siswa ke ujian ini',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPesertaCard(BuildContext context, Peserta peserta) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLulus = peserta.nilai >= widget.ujian.kkm;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: InkWell(
        onTap: () => _editNilai(peserta),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isLulus
                        ? [Colors.green.shade300, Colors.green.shade500]
                        : [Colors.red.shade300, Colors.red.shade500],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isLulus ? Icons.check : Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      peserta.namaSiswa ?? peserta.peserta,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIS: ${peserta.peserta}',
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isLulus
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${peserta.nilai}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isLulus ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isLulus ? 'Lulus' : 'Tidak Lulus',
                    style: TextStyle(
                      fontSize: 12,
                      color: isLulus ? Colors.green.shade600 : Colors.red.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _deletePeserta(peserta),
                icon: Icon(
                  Icons.delete_outline,
                  color: Colors.red.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Bottom Sheet untuk memilih siswa
class _SelectSiswaBottomSheet extends StatefulWidget {
  final List<Siswa> siswaList;

  const _SelectSiswaBottomSheet({required this.siswaList});

  @override
  State<_SelectSiswaBottomSheet> createState() => _SelectSiswaBottomSheetState();
}

class _SelectSiswaBottomSheetState extends State<_SelectSiswaBottomSheet> {
  final Set<String> _selectedNis = {};

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outline.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.person_add, color: Colors.purple.shade600, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pilih Siswa',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${widget.siswaList.length} siswa tersedia',
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colorScheme.outline.withOpacity(0.2)),
          Expanded(
            child: ListView.builder(
              itemCount: widget.siswaList.length,
              itemBuilder: (context, index) {
                final siswa = widget.siswaList[index];
                final isSelected = _selectedNis.contains(siswa.nis);

                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedNis.remove(siswa.nis);
                      } else {
                        _selectedNis.add(siswa.nis);
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.purple.withOpacity(0.05) : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.purple.withOpacity(0.1)
                                : colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: isSelected
                                ? Icon(Icons.check, color: Colors.purple.shade600)
                                : Text(
                                    siswa.nama.substring(0, 1).toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: colorScheme.onSurface.withOpacity(0.6),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                siswa.nama,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.purple.shade700 : null,
                                ),
                              ),
                              Text(
                                'NIS: ${siswa.nis}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Checkbox(
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedNis.add(siswa.nis);
                              } else {
                                _selectedNis.remove(siswa.nis);
                              }
                            });
                          },
                          activeColor: Colors.purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(color: colorScheme.outline.withOpacity(0.2)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _selectedNis.isEmpty
                        ? null
                        : () {
                            final selectedSiswa = widget.siswaList
                                .where((s) => _selectedNis.contains(s.nis))
                                .toList();
                            Navigator.pop(context, selectedSiswa);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.purple.withOpacity(0.3),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Tambah (${_selectedNis.length})'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom Sheet untuk edit nilai
class _EditNilaiBottomSheet extends StatelessWidget {
  final Peserta peserta;
  final int kkm;
  final TextEditingController controller;

  const _EditNilaiBottomSheet({
    required this.peserta,
    required this.kkm,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.edit, color: Colors.purple.shade600, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Nilai',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      peserta.namaSiswa ?? peserta.peserta,
                      style: TextStyle(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          CustomTextField(
            controller: controller,
            label: 'Nilai',
            hint: 'Masukkan nilai (0-100)',
            prefixIcon: Icons.grade_outlined,
            keyboardType: TextInputType.number,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: Colors.amber.shade700),
                const SizedBox(width: 8),
                Text(
                  'KKM: $kkm',
                  style: TextStyle(
                    color: Colors.amber.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    final nilai = int.tryParse(controller.text.trim());
                    if (nilai != null && nilai >= 0 && nilai <= 100) {
                      Navigator.pop(context, nilai);
                    } else {
                      ErrorHandler.showError(
                        context,
                        ValidationException(
                          'Nilai tidak valid',
                          details: 'Nilai harus antara 0-100',
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Bottom Sheet untuk konfirmasi hapus
class _DeleteConfirmBottomSheet extends StatelessWidget {
  final Peserta peserta;

  const _DeleteConfirmBottomSheet({required this.peserta});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outline.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.delete_outline, color: Colors.red.shade600, size: 40),
          ),
          const SizedBox(height: 20),
          const Text(
            'Hapus Peserta?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Apakah Anda yakin ingin menghapus "${peserta.namaSiswa}" dari ujian ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
