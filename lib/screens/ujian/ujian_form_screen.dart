import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/exceptions/app_exception.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/error_handler.dart';
import '../../repositories/mata_pelajaran_repository.dart';
import '../../repositories/ujian_repository.dart';
import '../../models/mata_pelajaran.dart';
import '../../models/ujian.dart';

class UjianFormScreen extends StatefulWidget {
  final Ujian? ujian;

  const UjianFormScreen({super.key, this.ujian});

  @override
  State<UjianFormScreen> createState() => _UjianFormScreenState();
}

class _UjianFormScreenState extends State<UjianFormScreen> {
  final _ujianRepository = UjianRepository();
  final _matpelRepository = MataPelajaranRepository();
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kkmController = TextEditingController();
  final _dateFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');

  List<MataPelajaran> _mataPelajaranList = [];
  MataPelajaran? _selectedMataPelajaran;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isLoadingMatpel = true;
  AppException? _loadError;

  bool get _isEdit => widget.ujian != null;

  @override
  void initState() {
    super.initState();
    _loadMataPelajaran();
    if (_isEdit) {
      _namaController.text = widget.ujian!.namaUjian;
      _kkmController.text = widget.ujian!.kkm.toString();
      _selectedDate = DateTime.parse(widget.ujian!.tanggal);
    } else {
      _kkmController.text = '75';
    }
  }

  Future<void> _loadMataPelajaran() async {
    final result = await _matpelRepository.getAll();

    if (mounted) {
      result.when(
        success: (matpelList) {
          setState(() {
            _mataPelajaranList = matpelList;
            _isLoadingMatpel = false;
            if (_isEdit && widget.ujian != null) {
              _selectedMataPelajaran = matpelList.firstWhere(
                (m) => m.idMatpel == widget.ujian!.idMatpel,
                orElse: () => matpelList.first,
              );
            } else if (matpelList.isNotEmpty) {
              _selectedMataPelajaran = matpelList.first;
            }
          });
        },
        failure: (exception) {
          setState(() {
            _isLoadingMatpel = false;
            _loadError = exception;
          });
        },
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kkmController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Colors.orange,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMataPelajaran == null) {
      ErrorHandler.showError(
        context,
        ValidationException('Pilih mata pelajaran terlebih dahulu'),
      );
      return;
    }

    setState(() => _isLoading = true);

    final ujian = Ujian(
      idUjian: widget.ujian?.idUjian,
      namaUjian: _namaController.text.trim(),
      idMatpel: _selectedMataPelajaran!.idMatpel!,
      tanggal: DateFormat('yyyy-MM-dd').format(_selectedDate),
      kkm: int.parse(_kkmController.text.trim()),
    );

    final result = _isEdit
        ? await _ujianRepository.update(ujian)
        : await _ujianRepository.insert(ujian);

    if (mounted) {
      setState(() => _isLoading = false);

      result.when(
        success: (_) {
          Navigator.pop(context, true);
          ErrorHandler.showSuccess(
            context,
            _isEdit ? 'Ujian berhasil diupdate' : 'Ujian berhasil ditambahkan',
          );
        },
        failure: (exception) {
          ErrorHandler.showError(context, exception);
        },
      );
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
          _isEdit ? 'Edit Ujian' : 'Tambah Ujian',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoadingMatpel
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? ErrorStateWidget(
                  exception: _loadError!,
                  onRetry: () {
                    setState(() {
                      _isLoadingMatpel = true;
                      _loadError = null;
                    });
                    _loadMataPelajaran();
                  },
                )
              : _mataPelajaranList.isEmpty
                  ? _buildEmptyState(context)
                  : _buildForm(context),
      bottomNavigationBar: _isLoadingMatpel || _loadError != null || _mataPelajaranList.isEmpty
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: CustomButton(
                label: _isEdit ? 'Simpan Perubahan' : 'Tambah Ujian',
                icon: _isEdit ? Icons.save_outlined : Icons.add,
                isLoading: _isLoading,
                backgroundColor: Colors.orange,
                onPressed: _save,
              ),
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
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.warning_amber, size: 64, color: Colors.orange.shade600),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Mata Pelajaran',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan mata pelajaran terlebih dahulu sebelum membuat ujian',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(
              label: 'Kembali',
              icon: Icons.arrow_back,
              backgroundColor: Colors.orange,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              controller: _namaController,
              label: 'Nama Ujian',
              hint: 'Contoh: UTS Semester 1',
              prefixIcon: Icons.assignment_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama ujian tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            CustomDropdownField<MataPelajaran>(
              value: _selectedMataPelajaran,
              label: 'Mata Pelajaran',
              hint: 'Pilih mata pelajaran',
              prefixIcon: Icons.book_outlined,
              items: _mataPelajaranList
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.namaMatpel),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedMataPelajaran = value),
              validator: (value) {
                if (value == null) {
                  return 'Pilih mata pelajaran';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            CustomDateField(
              value: _selectedDate,
              label: 'Tanggal Ujian',
              prefixIcon: Icons.event_outlined,
              formatter: (date) => _dateFormat.format(date),
              onTap: _selectDate,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: _kkmController,
              label: 'KKM (Kriteria Ketuntasan Minimal)',
              hint: 'Masukkan nilai 0-100',
              prefixIcon: Icons.grade_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'KKM tidak boleh kosong';
                }
                final kkm = int.tryParse(value.trim());
                if (kkm == null || kkm < 0 || kkm > 100) {
                  return 'KKM harus antara 0-100';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
