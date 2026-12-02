import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/teacher_service.dart';
import '../../widgets/smart_pkl_header.dart';

class _TeacherGradeItem {
  final String nama;
  final String nis;
  final String dudi;
  final int hariHadir;
  final int totalHariWajib;
  final double? nilaiDudi;

  const _TeacherGradeItem({
    required this.nama,
    required this.nis,
    required this.dudi,
    required this.hariHadir,
    this.totalHariWajib = 60,
    this.nilaiDudi,
  });

  /// Skor Persentase Kehadiran (0 - 100): (hariHadir / totalHariWajib) * 100
  double get nilaiKehadiran {
    if (totalHariWajib <= 0) return 100.0;
    final pct = (hariHadir / totalHariWajib) * 100.0;
    return pct > 100.0 ? 100.0 : (pct < 0.0 ? 0.0 : pct);
  }

  /// Rumus Nilai Total: (50% * Nilai DU/DI) + (50% * Nilai Kehadiran)
  double? get nilaiTotal {
    if (nilaiDudi != null) {
      return (nilaiDudi! * 0.5) + (nilaiKehadiran * 0.5);
    }
    return null;
  }
}

/// ==============================================================================
/// TAB REKAPITULASI NILAI AKHIR GABUNGAN GURU PEMBIMBING (READ-ONLY)
/// Menampilkan rincian Nilai DU/DI (50%), Nilai Kehadiran (50%), dan Nilai Akhir
/// seluruh siswa bimbingan tanpa fitur unduh/cetak.
/// ==============================================================================
class GuruNilaiTab extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const GuruNilaiTab({
    super.key,
    this.onNavigateTab,
  });

  @override
  State<GuruNilaiTab> createState() => _GuruNilaiTabState();
}

class _GuruNilaiTabState extends State<GuruNilaiTab> {
  bool _isLoading = true;
  List<_TeacherGradeItem> _students = [];

  @override
  void initState() {
    super.initState();
    _loadAssessments();
  }

  Future<void> _loadAssessments() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final placements = await TeacherService.getAssessments();
      final List<_TeacherGradeItem> items = [];

      for (final p in placements) {
        final student = p['student'] as Map<String, dynamic>?;
        final location = p['location'] as Map<String, dynamic>?;

        final dudiScore = p['dudi_score'] != null
            ? double.tryParse(p['dudi_score'].toString())
            : (p['assessment'] != null && p['assessment']['dudi_score'] != null
                ? double.tryParse(p['assessment']['dudi_score'].toString())
                : null);

        int attendancesCount = 0;
        if (p['attendances_count'] != null) {
          attendancesCount = int.tryParse(p['attendances_count'].toString()) ?? 0;
        }

        int totalWorkDays = 60;
        if (location != null && location['total_work_days'] != null) {
          totalWorkDays = int.tryParse(location['total_work_days'].toString()) ?? 60;
        }

        if (student != null) {
          items.add(
            _TeacherGradeItem(
              nama: student['name']?.toString() ?? 'Siswa',
              nis: student['nis']?.toString() ?? '-',
              dudi: location?['name']?.toString() ?? 'Mitra DU/DI',
              hariHadir: attendancesCount,
              totalHariWajib: totalWorkDays > 0 ? totalWorkDays : 60,
              nilaiDudi: dudiScore,
            ),
          );
        }
      }

      if (mounted) {
        setState(() {
          _students = items;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get _totalSiswa => _students.length;
  int get _totalAkumulasiHadir => _students.fold(0, (sum, s) => sum + s.hariHadir);

  double? get _rataRataNilaiDudi {
    final graded = _students.where((s) => s.nilaiDudi != null).toList();
    if (graded.isEmpty) return null;
    return graded.fold(0.0, (acc, s) => acc + s.nilaiDudi!) / graded.length;
  }

  double? get _rataRataNilaiKehadiran {
    if (_students.isEmpty) return null;
    return _students.fold(0.0, (acc, s) => acc + s.nilaiKehadiran) / _students.length;
  }

  double? get _rataRataNilaiTotal {
    final graded = _students.where((s) => s.nilaiTotal != null).toList();
    if (graded.isEmpty) return null;
    return graded.fold(0.0, (acc, s) => acc + s.nilaiTotal!) / graded.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SmartPklHeader(
              title: 'Rekap Nilai',
              onProfileTap: () => widget.onNavigateTab?.call(4),
            ),
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF2563EB),
                backgroundColor: Color(0xFFEFF6FF),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadAssessments,
                color: const Color(0xFF2563EB),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. BANNER FORMULA NILAI PKL (Seragam dengan Admin)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 18),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Formula Penilaian PKL',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF08A),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Bobot 50% : 50%',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF854D0E),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Nilai Akhir = ',
                                      style: TextStyle(color: Colors.white70, fontSize: 12),
                                    ),
                                    Text(
                                      '(50% × Nilai DU/DI) + (50% × Nilai Kehadiran)',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2. HEADER TABEL REKAP NILAI
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tabel Nilai & Kehadiran Siswa',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Text(
                              '$_totalSiswa Siswa Bimbingan',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 3. TABEL NILAI AKHIR (MODE LIHAT SAJA / READ-ONLY)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(14),
                                  topRight: Radius.circular(14),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: Text(
                                      'Nama Siswa / DU/DI',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'DU/DI (50%)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Hadir (50%)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0D9488)),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Nilai Akhir',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (_isLoading && _students.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
                              )
                            else if (_students.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                                child: Center(
                                  child: Text(
                                    'Belum ada data penempatan atau nilai siswa bimbingan.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                  ),
                                ),
                              )
                            else
                              ..._students.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final s = entry.value;
                                return Column(
                                  children: [
                                    if (idx > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                    _buildStudentRow(s),
                                  ],
                                );
                              }),

                            // Footer: Total / Rata-rata
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF8FAFC),
                                border: Border(
                                  top: BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                                ),
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(14),
                                  bottomRight: Radius.circular(14),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'TOTAL / RATA-RATA',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          'Akumulasi Hadir: $_totalAkumulasiHadir Hari',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF16A34A),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      _rataRataNilaiDudi != null ? _rataRataNilaiDudi!.toStringAsFixed(1) : '-',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      _rataRataNilaiKehadiran != null ? '${_rataRataNilaiKehadiran!.toStringAsFixed(0)}%' : '-',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0D9488),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          _rataRataNilaiTotal != null ? _rataRataNilaiTotal!.toStringAsFixed(1) : '-',
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF16A34A),
                                          ),
                                        ),
                                        const Text(
                                          'Rata Total',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: const [
                          Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFF64748B)),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Rekapitulasi nilai akhir bersifat hanya baca bagi Guru Pembimbing.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentRow(_TeacherGradeItem s) {
    final String nilaiDudiText = s.nilaiDudi != null
        ? (s.nilaiDudi! % 1 == 0 ? s.nilaiDudi!.toInt().toString() : s.nilaiDudi!.toStringAsFixed(1))
        : '-';
    final String nilaiKehadiranText = s.nilaiKehadiran.toStringAsFixed(1);
    final String nilaiTotalText = s.nilaiTotal != null ? s.nilaiTotal!.toStringAsFixed(1) : '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.nama,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  '${s.dudi} • NIS ${s.nis}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Hadir: ${s.hariHadir}/${s.totalHariWajib} Hari (${s.nilaiKehadiran.toStringAsFixed(0)}%)',
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              nilaiDudiText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: s.nilaiDudi != null ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              nilaiKehadiranText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D9488),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              nilaiTotalText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: s.nilaiTotal != null ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
