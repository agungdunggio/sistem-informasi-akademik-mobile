import 'package:flutter/material.dart';
import 'package:sistem_informasi_akademik/core/widgets/feature_card.dart';
import 'package:sistem_informasi_akademik/core/widgets/quick_action_card.dart';
import 'package:sistem_informasi_akademik/core/widgets/stat_card.dart';
import 'package:sistem_informasi_akademik/repositories/report_repository.dart';
import 'siswa/siswa_list_screen.dart';
import 'mata_pelajaran/mata_pelajaran_list_screen.dart';
import 'ujian/ujian_list_screen.dart';
import 'nilai/input_nilai_screen.dart';
import 'reports/report_ujian_by_date_screen.dart';
import 'reports/report_ujian_participants_screen.dart';
import 'reports/report_passed_all_screen.dart';
import 'reports/report_failed_students_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _HomeTab(),
          _InputDataTab(),
          _ReportTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Input Data',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}

// ==================== HOME TAB ====================
class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _reportRepository = ReportRepository();
  Map<String, int> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final result = await _reportRepository.getStatistics();
    if (mounted) {
      setState(() {
        _isLoading = false;
        result.when(
          success: (data) => _stats = data,
          failure: (_) => _stats = {},
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _loadStats,
      child: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Sistem Informasi\nAkademik',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.primaryContainer,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -30,
                      bottom: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Statistics Section
                Text(
                  'Statistik',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  Column(
                    children: [
                      // Main stats row
                      SizedBox(
                        height: 140,
                        child: Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                icon: Icons.people,
                                label: 'Total Siswa',
                                value: '${_stats['siswa'] ?? 0}',
                                color: Colors.blue,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SiswaListScreen()),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                icon: Icons.assignment,
                                label: 'Total Ujian',
                                value: '${_stats['ujian'] ?? 0}',
                                color: Colors.orange,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const UjianListScreen()),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Secondary stats row
                      Row(
                        children: [
                          Expanded(
                            child: StatCardMini(
                              icon: Icons.book,
                              label: 'Mata Pelajaran',
                              value: '${_stats['matpel'] ?? 0}',
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCardMini(
                              icon: Icons.person_pin,
                              label: 'Peserta Ujian',
                              value: '${_stats['peserta'] ?? 0}',
                              color: Colors.purple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Pass/Fail stats row
                      Row(
                        children: [
                          Expanded(
                            child: StatCardMini(
                              icon: Icons.check_circle,
                              label: 'Lulus',
                              value: '${_stats['lulus'] ?? 0}',
                              color: Colors.green.shade600,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCardMini(
                              icon: Icons.cancel,
                              label: 'Tidak Lulus',
                              value: '${_stats['tidak_lulus'] ?? 0}',
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 24),

                // Quick Actions
                Text(
                  'Akses Cepat',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.grade,
                        label: 'Input Nilai',
                        color: Colors.purple,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const InputNilaiScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.analytics,
                        label: 'Laporan',
                        color: Colors.teal,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ReportUjianParticipantsScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Feature Cards
                Text(
                  'Fitur Utama',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                FeatureCard(
                  isDifferent: true,
                  icon: Icons.emoji_events,
                  title: 'Siswa Berprestasi',
                  subtitle: 'Lihat siswa yang lulus semua ujian',
                  color: Colors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportPassedAllScreen()),
                  ),
                ),
                const SizedBox(height: 12),
                FeatureCard(
                  isDifferent: true,
                  icon: Icons.warning_amber,
                  title: 'Perlu Perhatian',
                  subtitle: 'Lihat siswa yang tidak lulus ujian',
                  color: Colors.red,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportFailedStudentsScreen()),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== INPUT DATA TAB ====================
class _InputDataTab extends StatelessWidget {
  const _InputDataTab();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Data'),
        centerTitle: true,
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade600],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_document, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kelola Data',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tambah, edit, dan hapus data akademik',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Menu Items
          FeatureCard(
            icon: Icons.people,
            title: 'Data Siswa',
            subtitle: 'Kelola informasi siswa',
            color: Colors.blue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SiswaListScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.book,
            title: 'Mata Pelajaran',
            subtitle: 'Kelola daftar mata pelajaran',
            color: Colors.green,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MataPelajaranListScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.assignment,
            title: 'Data Ujian',
            subtitle: 'Kelola jadwal dan informasi ujian',
            color: Colors.orange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UjianListScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.grade,
            title: 'Input Nilai',
            subtitle: 'Masukkan nilai peserta ujian',
            color: Colors.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InputNilaiScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== REPORT TAB ====================
class _ReportTab extends StatelessWidget {
  const _ReportTab();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        centerTitle: true,
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade400, Colors.teal.shade600],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.analytics, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Laporan & Analisis',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Lihat ringkasan dan statistik data',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Report Items
          FeatureCard(
            icon: Icons.calendar_month,
            title: 'Ujian by Tanggal',
            subtitle: 'Daftar ujian diurutkan berdasarkan tanggal',
            color: Colors.teal,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportUjianByDateScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.groups,
            title: 'Peserta Ujian',
            subtitle: 'Jumlah peserta per ujian',
            color: Colors.indigo,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportUjianParticipantsScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.emoji_events,
            title: 'Siswa Lulus Semua',
            subtitle: 'Siswa yang lulus semua ujian yang diikuti',
            color: Colors.amber,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportPassedAllScreen()),
            ),
          ),
          FeatureCard(
            icon: Icons.warning,
            title: 'Siswa Tidak Lulus',
            subtitle: 'Siswa yang tidak mencapai KKM',
            color: Colors.red,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportFailedStudentsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
