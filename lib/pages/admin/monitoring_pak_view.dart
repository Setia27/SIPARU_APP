import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../models/arsip_pak_model.dart';
import '../../services/database_service.dart';
import '../../services/pdf_generator_service.dart';
import '../../services/drive_service.dart';
import '../../widgets/cetak_pak_dialog.dart';

class MonitoringPakView extends StatefulWidget {
  const MonitoringPakView({super.key});

  @override
  State<MonitoringPakView> createState() => _MonitoringPakViewState();
}

class _MonitoringPakViewState extends State<MonitoringPakView> {
  List<GuruModel> _allGuru = [];
  List<GuruModel> _filteredGuru = [];
  List<RiwayatKinerjaModel> _semuaRiwayat = [];
  List<ArsipPakModel> _semuaArsip = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final allData = await DatabaseService.fetchAllData();
      if (mounted) {
        setState(() {
          _allGuru = allData.daftarGuru;
          _semuaRiwayat = allData.daftarRiwayat;
          _semuaArsip = allData.daftarArsip;
          _filteredGuru = _allGuru;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _hitungTotalAkSinkron(GuruModel guru) {
    final riwayatGuru = _semuaRiwayat.where((r) => r.nip == guru.nip).toList();
    final double totalKonversi = riwayatGuru.isNotEmpty
        ? riwayatGuru.fold(0.0, (sum, item) => sum + item.akDidapat)
        : guru.totalAk;
    return guru.akIntegrasi + totalKonversi + guru.akPendidikan;
  }

  void _filterSearch(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _filteredGuru = _allGuru.where((g) {
        return g.namaLengkap.toLowerCase().contains(_searchQuery) ||
            g.nip.contains(_searchQuery) ||
            g.golongan.toLowerCase().contains(_searchQuery);
      }).toList();
    });
  }

  Future<void> _tampilkanDialogKelolaArsip(GuruModel guru) async {
    final arsipGuru = _semuaArsip.where((a) => a.nip == guru.nip).toList()
      ..sort((a, b) => a.tahunLabel.compareTo(b.tahunLabel));

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Kelola Berkas PAK Resmi - ${guru.namaLengkap}'),
          content: SizedBox(
            width: 460,
            child: arsipGuru.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Belum ada berkas PAK bertanda tangan yang diunggah untuk guru ini.',
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: arsipGuru.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, index) {
                      final item = arsipGuru[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red,
                        ),
                        title: Text(
                          item.tahunLabel,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          item.namaFile,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                          ),
                          tooltip: 'Hapus Berkas Ini',
                          onPressed: () async {
                            final yakin = await showDialog<bool>(
                              context: ctx,
                              builder: (c) => AlertDialog(
                                title: const Text('Hapus Berkas PAK?'),
                                content: Text(
                                  'Yakin ingin menghapus berkas "${item.tahunLabel}"? Setelah dihapus, periode ini dapat diunggah ulang.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: const Text('Batal'),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Ya, Hapus'),
                                  ),
                                ],
                              ),
                            );

                            if (yakin != true) return;

                            final res = await DatabaseService.hapusArsipPdf(
                              nip: guru.nip,
                              tahunLabel: item.tahunLabel,
                            );

                            if (!ctx.mounted) return;
                            if (res['status'] == 'success') {
                              setDlgState(() => arsipGuru.removeAt(index));
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    res['message'] ?? 'Berkas dihapus',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              _fetchData();
                            } else {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    res['message'] ?? 'Gagal menghapus',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Pencarian Responsif (Menumpuk di HP, Bersebelahan di Laptop/Monitor)
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 650;
            if (isMobile) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Monitoring & Cetak Penetapan Angka Kredit (PAK)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: _filterSearch,
                    decoration: InputDecoration(
                      hintText: 'Cari Nama / NIP / Golongan...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Monitoring & Cetak Penetapan Angka Kredit (PAK)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 300,
                  child: TextField(
                    onChanged: _filterSearch,
                    decoration: InputDecoration(
                      hintText: 'Cari Nama / NIP / Golongan...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        if (_isLoading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_filteredGuru.isEmpty)
          const Expanded(
            child: Center(child: Text('Belum ada data guru terdaftar.')),
          )
        else
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: DataTable(
                        columnSpacing: 24,
                        dataRowMaxHeight: 125,
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFEFF6FF),
                        ),
                        columns: const [
                          DataColumn(
                            label: Text(
                              'Nama Lengkap',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'NIP',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Gol / Jenjang',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Total AK',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Target AK',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Status',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Aksi',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: _filteredGuru.map((guru) {
                          final totalSinkron = _hitungTotalAkSinkron(guru);
                          final memenuhi =
                              totalSinkron >= guru.pengurangPangkat;
                          final arsipGuru = _semuaArsip
                              .where((a) => a.nip == guru.nip)
                              .toList();
                          return DataRow(
                            cells: [
                              // 1. Nama Lengkap
                              DataCell(
                                Text(
                                  guru.namaLengkap,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              // 2. NIP
                              DataCell(Text(guru.nip)),
                              // 3. Gol / Jenjang
                              DataCell(
                                Text('${guru.golongan} - ${guru.jenjang}'),
                              ),
                              // 4. Total AK
                              DataCell(Text(totalSinkron.toStringAsFixed(3))),
                              // 5. Target AK
                              DataCell(
                                Text(guru.pengurangPangkat.toStringAsFixed(3)),
                              ),
                              // 6. Status
                              DataCell(
                                Chip(
                                  label: Text(
                                    memenuhi ? 'Memenuhi' : 'Belum Cukup',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                  backgroundColor: memenuhi
                                      ? Colors.green
                                      : Colors.orange,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                              // 7. Aksi (3 Tombol Vertikal)
                              DataCell(
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // TOMBOL 1: CETAK PAK
                                      SizedBox(
                                        width: 125,
                                        height: 32,
                                        child: ElevatedButton.icon(
                                          onPressed: () async {
                                            final riwayatGuru =
                                                _semuaRiwayat
                                                    .where(
                                                      (r) => r.nip == guru.nip,
                                                    )
                                                    .toList()
                                                  ..sort(
                                                    (a, b) => a.tahun.compareTo(
                                                      b.tahun,
                                                    ),
                                                  );
                                            final hasilDialog =
                                                await CetakPakDialog.show(
                                                  context,
                                                  guru,
                                                  riwayatGuru,
                                                );
                                            if (hasilDialog == null) return;
                                            final pdfBytes =
                                                await PdfGeneratorService.generatePakPdf(
                                                  guru: guru,
                                                  isTte: hasilDialog.isTte,
                                                  riwayatKinerja: hasilDialog
                                                      .riwayatTerpilih,
                                                  tanggalSurat:
                                                      hasilDialog.tanggalSurat,
                                                  nomorUrutSurat:
                                                      hasilDialog.nomorUrut,
                                                  minPangkat: guru.targetAk,
                                                );
                                            final fileName =
                                                'PAK_${guru.nip}${hasilDialog.tanggalSurat.year}${hasilDialog.isTte ? "TTE" : "MANUAL"}.pdf';
                                            await PdfGeneratorService.downloadOrPrintPdf(
                                              pdfBytes,
                                              fileName,
                                            );
                                            await DriveService.uploadPdfToSiparu(
                                              pdfBytes: pdfBytes,
                                              fileName: fileName,
                                              nip: guru.nip,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.picture_as_pdf,
                                            size: 15,
                                          ),
                                          label: const Text(
                                            'Cetak PAK',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF1D4ED8,
                                            ),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      // TOMBOL 2: UPLOAD TTD (Cegah Duplikat Periode)
                                      SizedBox(
                                        width: 125,
                                        height: 32,
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final daftarPeriode = [
                                              '2022 (PAK Integrasi)',
                                              '2023 (Januari-Desember)',
                                              '2024 (Januari-Desember)',
                                              '2025 (TW 1 / Jan-Mar)',
                                              '2025 (TW 2-4 / Apr-Des)',
                                              '2025 (Januari-Desember)',
                                              '2026 (TW 1 / Jan-Mar)',
                                              '2026 (TW 2 / Apr-Jun)',
                                              '2026 (TW 3 / Jul-Sep)',
                                              '2026 (TW 4 / Okt-Des)',
                                              '2026 (TW 1-2 / Jan-Jun)',
                                              '2026 (TW 3-4 / Jul-Des)',
                                              '2026 (TW 1-3 / Jan-Sep)',
                                              '2026 (TW 2-4 / Apr-Des)',
                                              '2026 (Januari-Desember)',
                                              '2027 (Januari-Desember)',
                                            ];
                                            String tahunTerpilih = daftarPeriode
                                                .firstWhere(
                                                  (p) => !arsipGuru.any(
                                                    (a) => a.tahunLabel == p,
                                                  ),
                                                  orElse: () =>
                                                      daftarPeriode.first,
                                                );
                                            final String?
                                            konfirmasiTahun = await showDialog(
                                              context: context,
                                              builder: (ctx) => StatefulBuilder(
                                                builder: (ctx, setDlgState) {
                                                  final sudahAda = arsipGuru
                                                      .any(
                                                        (a) =>
                                                            a.tahunLabel ==
                                                            tahunTerpilih,
                                                      );
                                                  return AlertDialog(
                                                    title: Text(
                                                      'Upload PAK Resmi - ${guru.namaLengkap}',
                                                    ),
                                                    content: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                          'Pilih Tahun / Periode Dokumen PAK yang akan diunggah:',
                                                        ),
                                                        const SizedBox(
                                                          height: 12,
                                                        ),
                                                        DropdownButtonFormField(
                                                          initialValue: tahunTerpilih,
                                                          isExpanded: true,
                                                          decoration:
                                                              const InputDecoration(
                                                                labelText: 'Tahun / Periode PAK',
                                                                border:
                                                                    OutlineInputBorder(),
                                                              ),
                                                          items: daftarPeriode.map((
                                                            t,
                                                          ) {
                                                            final terkunci =
                                                                arsipGuru.any(
                                                                  (a) =>
                                                                      a.tahunLabel ==
                                                                      t,
                                                                );
                                                            return DropdownMenuItem(
                                                              value: t,
                                                              child: Text(
                                                                terkunci
                                                                    ? '$t (Sudah Diupload ✓)'
                                                                    : t,
                                                                style: TextStyle(
                                                                  color:
                                                                      terkunci
                                                                      ? Colors
                                                                            .grey
                                                                      : Colors
                                                                            .black87,
                                                                ),
                                                              ),
                                                            );
                                                          }).toList(),
                                                          onChanged: (v) =>
                                                              setDlgState(
                                                                () =>
                                                                    tahunTerpilih =
                                                                        v!,
                                                              ),
                                                        ),
                                                        if (sudahAda) ...[
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          const Text(
                                                            'Periode ini sudah pernah diupload. Hapus berkas lama lewat tombol "Hapus PDF" jika ingin menggantinya.',
                                                            style: TextStyle(
                                                              color: Colors.red,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(ctx),
                                                        child: const Text(
                                                          'Batal',
                                                        ),
                                                      ),
                                                      ElevatedButton.icon(
                                                        onPressed: sudahAda
                                                            ? null
                                                            : () => Navigator.pop(
                                                                ctx,
                                                                tahunTerpilih,
                                                              ),
                                                        icon: const Icon(
                                                          Icons.folder_open,
                                                        ),
                                                        label: const Text(
                                                          'Pilih File PDF',
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              ),
                                            );
                                            if (konfirmasiTahun == null) return;
                                            final files =
                                                await FilePicker.pickFiles(
                                                  type: FileType.custom,
                                                  allowedExtensions: ['pdf'],
                                                );
                                            if (files.isEmpty) return;
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Mengunggah PAK $konfirmasiTahun ke Google Drive...',
                                                ),
                                              ),
                                            );
                                            final fileBytes = await files.first
                                                .readAsBytes();
                                            final labelBersih = konfirmasiTahun
                                                .replaceAll(' ', '')
                                                .replaceAll('(', '')
                                                .replaceAll(')', '')
                                                .replaceAll('/', '-');
                                            final fileName =
                                                'PAK_RESMI_TTD${guru.nip}_$labelBersih.pdf';
                                            final urlDrive =
                                                await DriveService.uploadPdfToSiparu(
                                                  pdfBytes: fileBytes,
                                                  fileName: fileName,
                                                  nip: guru.nip,
                                                  isResmiTtd: true,
                                                  namaLengkap: guru.namaLengkap,
                                                  tahunLabel: konfirmasiTahun,
                                                );
                                            if (!context.mounted) return;
                                            if (urlDrive.isNotEmpty) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'PAK $konfirmasiTahun berhasil diunggah & tersedia di akun guru!',
                                                  ),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                              _fetchData();
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.upload_file,
                                            size: 15,
                                            color: Colors.green,
                                          ),
                                          label: const Text(
                                            'Upload TTD',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                              color: Colors.green,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      // TOMBOL 3: KELOLA / HAPUS PDF
                                      SizedBox(
                                        width: 125,
                                        height: 32,
                                        child: OutlinedButton.icon(
                                          onPressed: arsipGuru.isEmpty
                                              ? null
                                              : () =>
                                                    _tampilkanDialogKelolaArsip(
                                                      guru,
                                                    ),
                                          icon: Icon(
                                            Icons.delete_outline,
                                            size: 15,
                                            color: arsipGuru.isEmpty
                                                ? Colors.grey
                                                : Colors.red,
                                          ),
                                          label: Text(
                                            'Hapus PDF (${arsipGuru.length})',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: arsipGuru.isEmpty
                                                  ? Colors.grey
                                                  : Colors.red,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: arsipGuru.isEmpty
                                                  ? Colors.grey.shade300
                                                  : Colors.red,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
