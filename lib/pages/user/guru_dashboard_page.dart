import 'package:flutter/material.dart';

import '../../models/arsip_pak_model.dart';
import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../services/database_service.dart';
import '../../widgets/ak_progress_card.dart';
import '../../widgets/siparu_brand_header.dart';
import '../login_page.dart';
import '../admin/widgets/dialog_ganti_sandi.dart';
import '../admin/widgets/kartu_arsip_pak_guru.dart';
import '../admin/widgets/kartu_riwayat_kinerja_guru.dart';

class GuruDashboardPage extends StatefulWidget {
  final GuruModel guru;
  const GuruDashboardPage({super.key, required this.guru});

  @override
  State<GuruDashboardPage> createState() => _GuruDashboardPageState();
}

class _GuruDashboardPageState extends State<GuruDashboardPage> {
  List<RiwayatKinerjaModel> _riwayatPribadi = [];
  List<ArsipPakModel> _daftarArsipPak = [];
  bool _isLoadingRiwayat = true;

  @override
  void initState() {
    super.initState();
    _loadRiwayatPribadi();
  }

  Future<void> _loadRiwayatPribadi() async {
    setState(() => _isLoadingRiwayat = true);
    try {
      final allData = await DatabaseService.fetchAllData();

      final milikGuru =
          allData.daftarRiwayat.where((r) => r.nip == widget.guru.nip).toList()
            ..sort((a, b) => a.tahun.compareTo(b.tahun));

      final arsipGuru =
          allData.daftarArsip.where((a) => a.nip == widget.guru.nip).toList()
            ..sort((a, b) => a.tahunLabel.compareTo(b.tahunLabel));

      if (mounted) {
        setState(() {
          _riwayatPribadi = milikGuru;
          _daftarArsipPak = arsipGuru;
          _isLoadingRiwayat = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingRiwayat = false);
    }
  }

  double get _totalAkSinkron {
    final double totalKonversi = _riwayatPribadi.isNotEmpty
        ? _riwayatPribadi.fold(0.0, (sum, item) => sum + item.akDidapat)
        : widget.guru.totalAk;
    return widget.guru.akIntegrasi + totalKonversi + widget.guru.akPendidikan;
  }

  @override
  Widget build(BuildContext context) {
    final guru = widget.guru;
    final labelAkPendidikan = guru.tahunAkPendidikan.isNotEmpty
        ? 'AK Pendidikan (${guru.tahunAkPendidikan})'
        : 'AK Pendidikan';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E3A8A),
        elevation: 1,
        toolbarHeight: 68,
        title: const SiparuBrandHeader(
          logoSize: 40,
          subtitle: 'Portal Angka Kredit Guru • SMAN 1 Lembang',
        ),
        actions: [
          IconButton(
            onPressed: _loadRiwayatPribadi,
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Data',
          ),
          TextButton.icon(
            onPressed: () => DialogGantiSandi.show(context, guru.nip),
            icon: const Icon(Icons.lock_reset, color: Color(0xFF1E3A8A)),
            label: const Text(
              'Ganti Sandi',
              style: TextStyle(color: Color(0xFF1E3A8A)),
            ),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang, ${guru.namaLengkap}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'NIP: ${guru.nip}  •  ${guru.golongan} (${guru.jenjang})',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 20),
                        AkProgressCard(
                          guru: guru,
                          totalAkOverride: _totalAkSinkron,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            _buildSaldoChip(
                              'AK Integrasi (s.d. 2022)',
                              guru.akIntegrasi,
                              Colors.indigo,
                            ),
                            _buildSaldoChip(
                              'AK Konversi (2023+)',
                              _totalAkSinkron -
                                  guru.akIntegrasi -
                                  guru.akPendidikan,
                              Colors.blue,
                            ),
                            _buildSaldoChip(
                              labelAkPendidikan,
                              guru.akPendidikan,
                              Colors.teal,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                KartuArsipPakGuru(
                  guru: guru,
                  daftarArsipPak: _daftarArsipPak,
                  riwayatPribadi: _riwayatPribadi,
                  isLoading: _isLoadingRiwayat,
                ),
                const SizedBox(height: 20),
                KartuRiwayatKinerjaGuru(
                  riwayatPribadi: _riwayatPribadi,
                  isLoading: _isLoadingRiwayat,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaldoChip(String label, double nilai, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.shade200),
      ),
      child: Text(
        '$label: ${nilai.toStringAsFixed(3)}',
        style: TextStyle(
          color: color.shade900,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
