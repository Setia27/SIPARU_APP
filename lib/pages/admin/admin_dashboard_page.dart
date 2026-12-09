import 'package:flutter/material.dart';

import '../../widgets/siparu_brand_header.dart';
import '../login_page.dart';
import 'monitoring_pak_view.dart';
import 'input_kinerja_view.dart';
import 'tambah_guru_view.dart';
import 'update_pangkat_view.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;

  final List<String> _menuTitles = [
    'Monitoring & Cetak PAK',
    'Input Penilaian Kinerja',
    'Tambah Data Guru Baru',
    'Update Pangkat & Jenjang',
  ];

  final List<IconData> _menuIcons = [
    Icons.analytics_outlined,
    Icons.edit_note_outlined,
    Icons.person_add_alt_1_outlined,
    Icons.update_outlined,
  ];

  Widget _buildActivePage() {
    switch (_selectedIndex) {
      case 0:
        return const MonitoringPakView();
      case 1:
        return const InputKinerjaView();
      case 2:
        return const TambahGuruView();
      case 3:
        return const UpdatePangkatView();
      default:
        return const MonitoringPakView();
    }
  }

  Widget _buildSidebarContent({required bool isDrawer}) {
    return Container(
      width: 250,
      color: const Color(0xFF1E3A8A),
      child: Column(
        children: [
          if (isDrawer)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 42, 16, 20),
              color: const Color(0xFF172554),
              width: double.infinity,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SIPARU ADMIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'SMAN 1 Lembang',
                    style: TextStyle(color: Color(0xFF93C5FD), fontSize: 13),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              itemCount: _menuTitles.length,
              itemBuilder: (context, index) {
                final selected = _selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    selected: selected,
                    selectedTileColor: Colors.white.withValues(alpha: 0.16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: Icon(
                      _menuIcons[index],
                      color: selected ? Colors.white : Colors.white70,
                    ),
                    title: Text(
                      _menuTitles[index],
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white70,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 13.5,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      if (isDrawer) Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
          if (isDrawer) ...[
            const Divider(color: Colors.white24, height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFFCA5A5)),
              title: const Text(
                'Keluar Aplikasi',
                style: TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color.fromARGB(255, 37, 75, 179),
        elevation: 1,
        toolbarHeight: isMobile ? 60 : 68,
        title: SiparuBrandHeader(
          logoSize: isMobile ? 34 : 40,
          subtitle: isMobile
              ? 'Panel Admin'
              : 'Panel Admin Kepegawaian • SMAN 1 Lembang',
        ),
        actions: [
          if (!isMobile)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
        ],
      ),
      drawer: isMobile
          ? Drawer(child: _buildSidebarContent(isDrawer: true))
          : null,
      body: Row(
        children: [
          if (!isMobile) _buildSidebarContent(isDrawer: false),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 12 : 24),
              child: Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 14 : 20),
                  child: _buildActivePage(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
