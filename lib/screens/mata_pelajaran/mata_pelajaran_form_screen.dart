import 'package:flutter/material.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/error_handler.dart';
import '../../repositories/mata_pelajaran_repository.dart';
import '../../models/mata_pelajaran.dart';

class MataPelajaranFormScreen extends StatefulWidget {
  final MataPelajaran? mataPelajaran;

  const MataPelajaranFormScreen({super.key, this.mataPelajaran});

  @override
  State<MataPelajaranFormScreen> createState() => _MataPelajaranFormScreenState();
}

class _MataPelajaranFormScreenState extends State<MataPelajaranFormScreen> {
  final _repository = MataPelajaranRepository();
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  bool _isLoading = false;

  bool get _isEdit => widget.mataPelajaran != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _namaController.text = widget.mataPelajaran!.namaMatpel;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final matpel = MataPelajaran(
      idMatpel: widget.mataPelajaran?.idMatpel,
      namaMatpel: _namaController.text.trim(),
    );

    final result = _isEdit
        ? await _repository.update(matpel)
        : await _repository.insert(matpel);

    if (mounted) {
      setState(() => _isLoading = false);

      result.when(
        success: (_) {
          Navigator.pop(context, true);
          ErrorHandler.showSuccess(
            context,
            _isEdit ? 'Mata pelajaran berhasil diupdate' : 'Mata pelajaran berhasil ditambahkan',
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
          _isEdit ? 'Edit Mata Pelajaran' : 'Tambah Mata Pelajaran',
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
                controller: _namaController,
                label: 'Nama Mata Pelajaran',
                hint: 'Contoh: Matematika',
                prefixIcon: Icons.book_outlined,
                textCapitalization: TextCapitalization.words,
                autofocus: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama mata pelajaran tidak boleh kosong';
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
          label: _isEdit ? 'Simpan Perubahan' : 'Tambah Mata Pelajaran',
          icon: _isEdit ? Icons.save_outlined : Icons.add,
          isLoading: _isLoading,
          backgroundColor: Colors.green,
          onPressed: _save,
        ),
      ),
    );
  }
}
