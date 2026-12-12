import 'package:flutter/material.dart';

import '../../models/arsip_pak_model.dart';
import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../services/database_service.dart';
import '../../services/drive_service.dart';
import '../../services/pdf_generator_service.dart';
import '../../widgets/cetak_pak_dialog.dart';
import 'widgets/dialog_kelola_arsip.dart';
import 'widgets/dialog_upload_pak_ttd.dart';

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

  Future<void> _handleCetakPak(
    GuruModel guru,
    List<RiwayatKinerjaModel> riwayatGuru,
  ) async {
    final hasilDialog = await CetakPakDialog.show(context, guru, riwayatGuru);
    if (hasilDialog == null) return;

    final pdfBytes = await PdfGeneratorService.generatePakPdf(
      guru: guru,
      isTte: hasilDialog.isTte,
      riwayatKinerja: hasilDialog.riwayatTerpilih,
      tanggalSurat: hasilDialog.tanggalSurat,
      nomorUrutSurat: hasilDialog.nomorUrut,
      minPangkat: guru.targetAk,
    );
    final fileName =
        'PAK_${guru.nip}${hasilDialog.tanggalSurat.year}${hasilDialog.isTte ? "TTE" : "MANUAL"}.pdf';
    await PdfGeneratorService.downloadOrPrintPdf(pdfBytes, fileName);
    await DriveService.uploadPdfToSiparu(
      pdfBytes: pdfBytes,
      fileName: fileName,
      nip: guru.nip,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 650;
            final searchField = TextField(
              onChanged: _filterSearch,
              decoration: InputDecoration(
                hintText: 'Cari Nama / NIP / Golongan...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            );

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
                  searchField,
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
                SizedBox(width: 300, child: searchField),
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
        else if (_isLoading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_filteredGuru.isEmpty)
          const Expanded(
            child: Center(child: Text('Belum ada data guru terdaftar.')),
          )
        else
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // TAMPILAN MOBILE / LAYAR SEMPIT (< 700px): Bentuk Kartu Rapi
                if (constraints.maxWidth < 700) {
                  return ListView.separated(
                    itemCount: _filteredGuru.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final guru = _filteredGuru[index];
                      final totalSinkron = _hitungTotalAkSinkron(guru);
                      final memenuhi = totalSinkron >= guru.pengurangPangkat;
                      final arsipGuru = _semuaArsip
                          .where((a) => a.nip == guru.nip)
                          .toList();
                      final riwayatGuru =
                          _semuaRiwayat.where((r) => r.nip == guru.nip).toList()
                            ..sort((a, b) => a.tahun.compareTo(b.tahun));

                      return Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      guru.namaLengkap,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF1E3A8A),
                                      ),
                                    ),
                                  ),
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
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NIP: ${guru.nip} • ${guru.golongan} (${guru.jenjang})',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Total AK: ${totalSinkron.toStringAsFixed(3)} / Target: ${guru.pengurangPangkat.toStringAsFixed(3)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const Divider(height: 18),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        _handleCetakPak(guru, riwayatGuru),
                                    icon: const Icon(
                                      Icons.picture_as_pdf,
                                      size: 15,
                                    ),
                                    label: const Text(
                                      'Cetak PAK',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1D4ED8),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => DialogUploadPakTtd.show(
                                      context,
                                      guru: guru,
                                      riwayatGuru: riwayatGuru,
                                      arsipGuru: arsipGuru,
                                      onSuccessUpload: _fetchData,
                                    ),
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
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: arsipGuru.isEmpty
                                        ? null
                                        : () => DialogKelolaArsip.show(
                                            context,
                                            guru: guru,
                                            arsipGuru: arsipGuru,
                                            onArsipChanged: _fetchData,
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
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }

                // TAMPILAN DESKTOP / TABLET (>= 700px): Tabel Fleksibel dengan Scroll Horizontal Rapi
                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 16,
                      horizontalMargin: 12,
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
                        final memenuhi = totalSinkron >= guru.pengurangPangkat;
                        final arsipGuru = _semuaArsip
                            .where((a) => a.nip == guru.nip)
                            .toList();
                        final riwayatGuru =
                            _semuaRiwayat
                                .where((r) => r.nip == guru.nip)
                                .toList()
                              ..sort((a, b) => a.tahun.compareTo(b.tahun));

                        return DataRow(
                          cells: [
                            DataCell(
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 190,
                                ),
                                child: Text(
                                  guru.namaLengkap,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ),
                            DataCell(Text(guru.nip)),
                            DataCell(
                              Text('${guru.golongan} - ${guru.jenjang}'),
                            ),
                            DataCell(Text(totalSinkron.toStringAsFixed(3))),
                            DataCell(
                              Text(guru.pengurangPangkat.toStringAsFixed(3)),
                            ),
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
                                    SizedBox(
                                      width: 125,
                                      height: 32,
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _handleCetakPak(guru, riwayatGuru),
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
                                    SizedBox(
                                      width: 125,
                                      height: 32,
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            DialogUploadPakTtd.show(
                                              context,
                                              guru: guru,
                                              riwayatGuru: riwayatGuru,
                                              arsipGuru: arsipGuru,
                                              onSuccessUpload: _fetchData,
                                            ),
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
                                    SizedBox(
                                      width: 125,
                                      height: 32,
                                      child: OutlinedButton.icon(
                                        onPressed: arsipGuru.isEmpty
                                            ? null
                                            : () => DialogKelolaArsip.show(
                                                context,
                                                guru: guru,
                                                arsipGuru: arsipGuru,
                                                onArsipChanged: _fetchData,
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
                );
              },
            ),
          ),
      ],
    );
  }
}
