import 'package:flutter/material.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/error_handler.dart';
import '../../repositories/siswa_repository.dart';
import '../../models/siswa.dart';

class SiswaFormScreen extends StatefulWidget {
  final Siswa? siswa;

  const SiswaFormScreen({super.key, this.siswa});

  @override
  State<SiswaFormScreen> createState() => _SiswaFormScreenState();
}

class _SiswaFormScreenState extends State<SiswaFormScreen> {
  final _repository = SiswaRepository();
  final _formKey = GlobalKey<FormState>();
  final _nisController = TextEditingController();
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _isLoading = false;

  bool get _isEdit => widget.siswa != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _nisController.text = widget.siswa!.nis;
      _namaController.text = widget.siswa!.nama;
      _alamatController.text = widget.siswa!.alamat;
    }
  }

  @override
  void dispose() {
    _nisController.dispose();
    _namaController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final siswa = Siswa(
      nis: _nisController.text.trim(),
      nama: _namaController.text.trim(),
      alamat: _alamatController.text.trim(),
    );

    final result = _isEdit
        ? await _repository.update(siswa)
        : await _repository.insert(siswa);

    if (mounted) {
      setState(() => _isLoading = false);

      result.when(
        success: (_) {
          Navigator.pop(context, true);
          ErrorHandler.showSuccess(
            context,
            _isEdit ? 'Data siswa berhasil diupdate' : 'Data siswa berhasil ditambahkan',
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
          _isEdit ? 'Edit Siswa' : 'Tambah Siswa',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _nisController,
                label: 'Nomor Induk Siswa (NIS)',
                hint: 'Contoh: 2024001',
                prefixIcon: Icons.badge_outlined,
                enabled: !_isEdit,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'NIS tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _namaController,
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap siswa',
                prefixIcon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _alamatController,
                label: 'Alamat',
                hint: 'Masukkan alamat lengkap',
                prefixIcon: Icons.location_on_outlined,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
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
          label: _isEdit ? 'Simpan Perubahan' : 'Tambah Siswa',
          icon: _isEdit ? Icons.save_outlined : Icons.add,
          isLoading: _isLoading,
          onPressed: _save,
        ),
      ),
    );
  }
}
