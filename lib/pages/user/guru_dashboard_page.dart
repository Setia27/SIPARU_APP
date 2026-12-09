import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../models/arsip_pak_model.dart';
import '../../services/database_service.dart';
import '../../services/pdf_generator_service.dart';
import '../../widgets/siparu_brand_header.dart';
import '../../widgets/ak_progress_card.dart';
import '../login_page.dart';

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
  bool _isGeneratingDraft = false;

  @override
  void initState() {
    super.initState();
    _loadRiwayatPribadi();
  }

  Future<void> _loadRiwayatPribadi() async {
    setState(() => _isLoadingRiwayat = true);
    try {
      // Menggunakan 1x panggilan jaringan (fetchAllData)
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

  Future<void> _tampilkanDialogGantiSandi() async {
    final lamaCtrl = TextEditingController();
    final baruCtrl = TextEditingController();
    final konfirmasiCtrl = TextEditingController();
    bool isSubmitting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Ganti Kata Sandi Akun'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: lamaCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Kata Sandi Lama',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: baruCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Kata Sandi Baru (min. 6 karakter)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: konfirmasiCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Ulangi Kata Sandi Baru',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (baruCtrl.text.trim().length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Kata sandi baru minimal 6 karakter!',
                            ),
                          ),
                        );
                        return;
                      }
                      if (baruCtrl.text.trim() != konfirmasiCtrl.text.trim()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Konfirmasi kata sandi baru tidak cocok!',
                            ),
                          ),
                        );
                        return;
                      }

                      setDlgState(() => isSubmitting = true);
                      final res = await DatabaseService.gantiPassword(
                        nip: widget.guru.nip,
                        passwordLama: lamaCtrl.text.trim(),
                        passwordBaru: baruCtrl.text.trim(),
                      );
                      setDlgState(() => isSubmitting = false);

                      if (!ctx.mounted) return;
                      if (res['status'] == 'success') {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Kata sandi berhasil diperbarui!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                              res['message'] ?? 'Gagal mengubah kata sandi',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: Text(isSubmitting ? 'Menyimpan...' : 'Simpan Sandi'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bukaLinkPakResmi(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan dokumen PAK belum valid. Hubungi Admin kepegawaian.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _unduhDrafPakSementara() async {
    setState(() => _isGeneratingDraft = true);
    final pdfBytes = await PdfGeneratorService.generatePakPdf(
      guru: widget.guru,
      isTte: false,
      riwayatKinerja: _riwayatPribadi,
      minPangkat: widget.guru.targetAk,
    );
    await PdfGeneratorService.downloadOrPrintPdf(
      pdfBytes,
      'DRAF_PAK_${widget.guru.nip}.pdf',
    );
    if (mounted) setState(() => _isGeneratingDraft = false);
  }

  @override
  Widget build(BuildContext context) {
    final guru = widget.guru;
    final adaPakTerakhir = guru.linkPdfTerakhir.trim().isNotEmpty;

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
            onPressed: _tampilkanDialogGantiSandi,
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
                              'AK Pendidikan',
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
                        const Text(
                          'Arsip Dokumen Penetapan Angka Kredit (PAK) Resmi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih dan unduh dokumen PAK resmi yang telah ditandatangani Kepala Sekolah sesuai tahun penetapannya:',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        if (_isLoadingRiwayat)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_daftarArsipPak.isNotEmpty) ...[
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _daftarArsipPak.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final arsip = _daftarArsipPak[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.green.shade300,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      color: Colors.green.shade700,
                                      size: 26,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'PAK Tahun ${arsip.tahunLabel}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            arsip.namaFile,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    ElevatedButton.icon(
                                      onPressed: () =>
                                          _bukaLinkPakResmi(arsip.linkPdf),
                                      icon: const Icon(
                                        Icons.download,
                                        size: 18,
                                      ),
                                      label: const Text('Unduh PDF'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade700,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ] else if (adaPakTerakhir) ...[
                          ElevatedButton.icon(
                            onPressed: () =>
                                _bukaLinkPakResmi(guru.linkPdfTerakhir),
                            icon: const Icon(Icons.download_for_offline),
                            label: const Text('Unduh Dokumen PAK Terakhir'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: const Text(
                              'Belum ada dokumen PAK bertanda tangan resmi yang diunggah oleh Admin. Anda tetap dapat mengunduh pratinjau draf sementara di bawah ini:',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _isGeneratingDraft
                                ? null
                                : _unduhDrafPakSementara,
                            icon: const Icon(Icons.picture_as_pdf),
                            label: Text(
                              _isGeneratingDraft
                                  ? 'Menyiapkan Draf...'
                                  : 'Unduh Pratinjau Draf PAK',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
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
                        const Text(
                          'Riwayat Penilaian Kinerja Tahunan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_isLoadingRiwayat)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_riwayatPribadi.isEmpty)
                          const Text(
                            'Belum ada riwayat penilaian kinerja tahunan.',
                            style: TextStyle(color: Colors.black54),
                          )
                        else
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(
                                const Color(0xFFF8FAFC),
                              ),
                              columns: const [
                                DataColumn(
                                  label: Text(
                                    'Tahun',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Periodik',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Predikat',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Persentase',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Koefisien',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'AK Didapat',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              rows: _riwayatPribadi.map((r) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        '${r.tahun}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(r.periodik)),
                                    DataCell(Text(r.predikat)),
                                    DataCell(Text(r.persentase)),
                                    DataCell(
                                      Text(r.koefisien.toStringAsFixed(3)),
                                    ),
                                    DataCell(
                                      Text(
                                        r.akDidapat.toStringAsFixed(3),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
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
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: color.shade800,
        ),
      ),
    );
  }
}
