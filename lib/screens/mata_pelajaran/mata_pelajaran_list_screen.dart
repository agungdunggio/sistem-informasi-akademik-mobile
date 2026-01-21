import 'package:flutter/material.dart';
import '../../core/exceptions/app_exception.dart';
import '../../core/result/result.dart';
import '../../core/widgets/error_handler.dart';
import '../../repositories/mata_pelajaran_repository.dart';
import '../../models/mata_pelajaran.dart';
import 'mata_pelajaran_form_screen.dart';

class MataPelajaranListScreen extends StatefulWidget {
  const MataPelajaranListScreen({super.key});

  @override
  State<MataPelajaranListScreen> createState() => _MataPelajaranListScreenState();
}

class _MataPelajaranListScreenState extends State<MataPelajaranListScreen> {
  final _repository = MataPelajaranRepository();
  late Future<Result<List<MataPelajaran>>> _matpelFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _matpelFuture = _repository.getAll();
  }

  void _refresh() {
    setState(() {
      _loadData();
    });
  }

  Future<void> _editMatpel(MataPelajaran matpel) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MataPelajaranFormScreen(mataPelajaran: matpel)),
    );
    if (result == true) _refresh();
  }

  Future<void> _deleteMatpel(MataPelajaran matpel) async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _DeleteConfirmBottomSheet(
        title: 'Hapus Mata Pelajaran?',
        message: 'Apakah Anda yakin ingin menghapus mata pelajaran "${matpel.namaMatpel}"?\n\nSemua ujian terkait juga akan dihapus.',
      ),
    );

    if (confirm == true) {
      final result = await _repository.delete(matpel.idMatpel!);
      if (mounted) {
        result.when(
          success: (_) {
            _refresh();
            ErrorHandler.showSuccess(context, 'Mata pelajaran "${matpel.namaMatpel}" berhasil dihapus');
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
          'Mata Pelajaran',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MataPelajaranFormScreen()),
          );
          if (result == true) _refresh();
        },
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Mapel', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // Header Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade600],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.menu_book, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daftar Mata Pelajaran',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder<Result<List<MataPelajaran>>>(
                        future: _matpelFuture,
                        builder: (context, snapshot) {
                          final count = snapshot.data?.dataOrNull?.length ?? 0;
                          return Text(
                            '$count mata pelajaran',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: FutureBuilder<Result<List<MataPelajaran>>>(
              future: _matpelFuture,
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
                  success: (matpelList) {
                    if (matpelList.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: matpelList.length,
                      itemBuilder: (context, index) {
                        final matpel = matpelList[index];
                        return _buildMatpelCard(context, matpel);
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
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.book_outlined, size: 64, color: Colors.green.shade400),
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
              'Tap tombol "Tambah Mapel" untuk menambahkan mata pelajaran baru',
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

  Widget _buildMatpelCard(BuildContext context, MataPelajaran matpel) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      child: InkWell(
        onTap: () => _editMatpel(matpel),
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
                    colors: [Colors.green.shade300, Colors.green.shade500],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.book, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matpel.namaMatpel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _deleteMatpel(matpel),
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

class _DeleteConfirmBottomSheet extends StatelessWidget {
  final String title;
  final String message;

  const _DeleteConfirmBottomSheet({
    required this.title,
    required this.message,
  });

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
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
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
