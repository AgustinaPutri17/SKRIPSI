import 'package:flutter/material.dart';
import '../../core/services/teacher_service.dart';
import 'guru_beranda_tab.dart';
import 'guru_verifikasi_tab.dart';
import 'guru_projek_tab.dart';
import 'guru_nilai_tab.dart';
import 'guru_profil_tab.dart';

class GuruMainScreen extends StatefulWidget {
  final int initialIndex;

  const GuruMainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<GuruMainScreen> createState() => _GuruMainScreenState();
}

class _GuruMainScreenState extends State<GuruMainScreen> {
  late int _currentIndex;
  int _pendingJournals = 0;
  Key _berandaKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
    _loadBadges();
  }

  Future<void> _loadBadges() async {
    try {
      final data = await TeacherService.getDashboard();
      if (data != null && mounted) {
        setState(() {
          _pendingJournals = int.tryParse(data['journals_pending']?.toString() ?? '') ?? 0;
        });
      }
    } catch (_) {}
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index.clamp(0, 4);
      if (_currentIndex == 0) {
        _berandaKey = UniqueKey();
      }
    });
    _loadBadges();
  }

  @override
  Widget build(BuildContext context) {
    // 5 Tab Navigasi Guru Pembimbing:
    // 0: Dashboard (Beranda)
    // 1: Logbook (Verifikasi & Catatan Logbook Harian Siswa)
    // 2: Projek (Pemantauan & Bimbingan Projek Siswa)
    // 3: Nilai (Rekapitulasi Nilai Akhir Gabungan - Read-Only)
    // 4: Profil
    final List<Widget> pages = [
      GuruBerandaTab(key: _berandaKey, onNavigateTab: _onTabTapped),
      GuruVerifikasiTab(onNavigateTab: _onTabTapped),
      GuruProjekTab(onNavigateTab: _onTabTapped),
      GuruNilaiTab(onNavigateTab: _onTabTapped),
      const GuruProfilTab(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2563EB), // Blue primary accent matching mockup
          unselectedItemColor: const Color(0xFF64748B),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          items: [
            const BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.grid_view_outlined, size: 22),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.grid_view_rounded, size: 22),
              ),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Badge(
                  isLabelVisible: _pendingJournals > 0,
                  label: Text('$_pendingJournals', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: const Color(0xFFDC2626),
                  child: const Icon(Icons.fact_check_outlined, size: 22),
                ),
              ),
              activeIcon: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Badge(
                  isLabelVisible: _pendingJournals > 0,
                  label: Text('$_pendingJournals', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  backgroundColor: const Color(0xFFDC2626),
                  child: const Icon(Icons.fact_check_rounded, size: 22),
                ),
              ),
              label: 'Logbook',
            ),
            const BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.assignment_outlined, size: 22),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.assignment_rounded, size: 22),
              ),
              label: 'Projek',
            ),
            const BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.assessment_outlined, size: 22),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.assessment_rounded, size: 22),
              ),
              label: 'Nilai',
            ),
            const BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.person_outline_rounded, size: 22),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.person_rounded, size: 22),
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
