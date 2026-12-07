// Tambahkan di bagian atas admin_dashboard_page.dart:
import 'monitoring_pak_view.dart';
import 'input_kinerja_view.dart';
import 'update_pangkat_view.dart';
import 'tambah_guru_view.dart';

import 'package:flutter/material.dart';

import '../login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;
  Key _refreshKey = UniqueKey();

  final List<String> _menuTitles = [
    'Monitoring & Cetak PAK',
    'Input Penilaian Kinerja',
    'Update Kenaikan Pangkat',
    'Tambah Guru Baru',
  ];

  final List<IconData> _menuIcons = [
    Icons.analytics_outlined,
    Icons.edit_document,
    Icons.trending_up_rounded,
    Icons.person_add_alt_1_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header Atas (Identitas Sekolah + Tombol Muat Ulang & Logout)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo_sekolah.png', // Sesuaikan dengan nama file logo Anda
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SIPARU - Sistem Penetapan Angka Kredit Guru',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                        Text(
                          'SMAN 1 Lembang - Cabang Dinas Pendidikan Wilayah VI',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  // Pada tombol Muat Ulang di Header Atas:
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _refreshKey = UniqueKey();
                      });
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Muat Ulang'),
                  ),

                  const SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    ),
                    icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                    label: const Text(
                      'Keluar',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Area Konten: Sidebar Kiri + Panel Utama Kanan
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sidebar Menu
                  Container(
                    width: 260,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_menuTitles.length, (index) {
                        final isSelected = _selectedIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            selected: isSelected,
                            selectedTileColor: const Color(0xFF1D4ED8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            leading: Icon(
                              _menuIcons[index],
                              color: isSelected
                                  ? const Color(0xFF1D4ED8)
                                  : Colors.black87,
                            ),
                            title: Text(
                              _menuTitles[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected
                                    ? const Color.fromARGB(255, 39, 141, 250)
                                    : Colors.black87,
                              ),
                            ),
                            onTap: () => setState(() => _selectedIndex = index),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Panel Konten Dinamis (Nanti diisi masing-masing file view)
                  Expanded(
                    child: Container(
                      key: _refreshKey,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: const [
                          MonitoringPakView(),
                          InputKinerjaView(),
                          UpdatePangkatView(),
                          TambahGuruView(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
