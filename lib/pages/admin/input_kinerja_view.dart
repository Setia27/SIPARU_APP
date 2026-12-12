import 'package:flutter/material.dart';

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../services/database_service.dart';

class InputKinerjaView extends StatefulWidget {
  const InputKinerjaView({super.key});

  @override
  State<InputKinerjaView> createState() => _InputKinerjaViewState();
}

class _InputKinerjaViewState extends State<InputKinerjaView> {
  int _modeInput =
      0; // 0 = Penilaian Kinerja Tahunan, 1 = Peningkatan Pendidikan (S2/S3)
  List<GuruModel> _daftarGuru = [];
  List<RiwayatKinerjaModel> _semuaRiwayat = [];
  GuruModel? _selectedGuru;

  // State Mode 0: Kinerja Tahunan
  int _tahunPenilaian = 2023;
  String _predikat = 'Baik';
  double _koefisienTahunan = 12.5;
  String _periodikTerpilih = 'Januari-Desember';

  // State Mode 1: Peningkatan Pendidikan
  String _jenjangPendidikan = 'Magister (S2)';
  int _tahunPendidikan = DateTime.now().year;
  final _akPendidikanCtrl = TextEditingController(text: '37.500');

  bool _isSaving = false;
  bool _isLoadingData = true;

  final List<int> _daftarTahun = List.generate(
    10,
    (i) => 2023 + i,
  ); // 2023 s.d. 2032

  final Map<String, int> _opsiPeriodik = {
    'Januari-Desember': 12,
    'Januari-Maret (TW 1)': 3,
    'April-Juni (TW 2)': 3,
    'Juli-September (TW 3)': 3,
    'Oktober-Desember (TW 4)': 3,
    'Januari-Juni (TW 1-2)': 6,
    'Juli-Desember (TW 3-4)': 6,
    'April-September (TW 2-3)': 6,
    'Januari-September (TW 1-3)': 9,
    'April-Desember (TW 2-4)': 9,
  };

  final Map<String, double> _persentasePredikat = {
    'Sangat Baik': 1.50,
    'Baik': 1.00,
    'Butuh Perbaikan': 0.75,
    'Kurang': 0.50,
    'Sangat Kurang': 0.25,
  };

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoadingData = true);
    try {
      final results = await Future.wait([
        DatabaseService.getAllGuru(),
        DatabaseService.getAllRiwayatKinerja(),
      ]);
      if (mounted) {
        setState(() {
          _daftarGuru = results[0] as List<GuruModel>;
          _semuaRiwayat = results[1] as List<RiwayatKinerjaModel>;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  List<RiwayatKinerjaModel> get _riwayatGuruTerpilih {
    if (_selectedGuru == null) return [];
    final list = _semuaRiwayat
        .where((r) => r.nip == _selectedGuru!.nip)
        .toList();
    list.sort((a, b) => a.tahun.compareTo(b.tahun));
    return list;
  }

  int get _totalBulanTerpakaiTahunIni {
    if (_selectedGuru == null) return 0;
    int total = 0;
    for (final r in _riwayatGuruTerpilih.where(
      (item) => item.tahun == _tahunPenilaian,
    )) {
      total += _opsiPeriodik[r.periodik] ?? 12;
    }
    return total;
  }

  bool get _isTahunTerkunci {
    if (_selectedGuru == null) return false;
    final riwayatTahunIni = _riwayatGuruTerpilih.where(
      (r) => r.tahun == _tahunPenilaian,
    );

    final sudahAdaPeriodikSama = riwayatTahunIni.any(
      (r) => r.periodik == _periodikTerpilih,
    );
    final bulanBaru = _opsiPeriodik[_periodikTerpilih] ?? 12;
    final melebihi12Bulan = (_totalBulanTerpakaiTahunIni + bulanBaru) > 12;

    return sudahAdaPeriodikSama || melebihi12Bulan;
  }

  double get _hasilPerhitunganAk {
    final persen = _persentasePredikat[_predikat] ?? 1.0;
    final jumlahBulan = _opsiPeriodik[_periodikTerpilih] ?? 12;
    return (jumlahBulan / 12.0) * _koefisienTahunan * persen;
  }

  void _onPilihGuru(GuruModel? val) {
    setState(() {
      _selectedGuru = val;
      if (val != null) {
        if (val.jenjang.contains('Muda')) {
          _koefisienTahunan = 25.0;
        } else if (val.jenjang.contains('Madya')) {
          _koefisienTahunan = 37.5;
        } else if (val.jenjang.contains('Utama')) {
          _koefisienTahunan = 50.0;
        } else {
          _koefisienTahunan = 12.5;
        }
        // Otomatis hitung 25% dari target pangkat untuk AK Pendidikan
        final ak25Persen = val.targetAk * 0.25;
        _akPendidikanCtrl.text = ak25Persen.toStringAsFixed(3);
      }
    });
  }

  Future<void> _simpanNilaiKinerja() async {
    if (_selectedGuru == null || _isTahunTerkunci) return;
    setState(() => _isSaving = true);

    final int persenInt = ((_persentasePredikat[_predikat] ?? 1.0) * 100)
        .toInt();

    final res = await DatabaseService.updateAngkaKredit(
      nip: _selectedGuru!.nip,
      namaLengkap: _selectedGuru!.namaLengkap,
      tahun: _tahunPenilaian,
      bulan: _periodikTerpilih,
      predikat: _predikat.toUpperCase(),
      persentase: '$persenInt%',
      koefisien: _koefisienTahunan,
      tambahanAk: _hasilPerhitunganAk,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Selesai'),
        backgroundColor: res['status'] == 'success' ? Colors.green : Colors.red,
      ),
    );

    if (res['status'] == 'success') {
      final updatedRiwayat = await DatabaseService.getAllRiwayatKinerja();
      if (mounted) {
        setState(() => _semuaRiwayat = updatedRiwayat);
      }
    }

    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _simpanAkPendidikan() async {
    if (_selectedGuru == null) return;
    final nilaiAk =
        double.tryParse(_akPendidikanCtrl.text.trim().replaceAll(',', '.')) ??
        0.0;
    if (nilaiAk <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nilai AK Pendidikan yang valid (> 0)'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final res = await DatabaseService.updateAkPendidikan(
      nip: _selectedGuru!.nip,
      akPendidikan: nilaiAk,
      tahunAkPendidikan: _tahunPendidikan.toString(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'AK Pendidikan disimpan'),
        backgroundColor: res['status'] == 'success' ? Colors.green : Colors.red,
      ),
    );
    if (res['status'] == 'success') {
      _fetchInitialData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final riwayatGuru = _riwayatGuruTerpilih;
    final terkunci = _isTahunTerkunci;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Input Penilaian Kinerja & Peningkatan Pendidikan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    icon: Icon(Icons.assignment_turned_in),
                    label: Text('Kinerja Tahunan'),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: Icon(Icons.school),
                    label: Text('Pendidikan (S2/S3)'),
                  ),
                ],
                selected: {_modeInput},
                onSelectionChanged: (val) =>
                    setState(() => _modeInput = val.first),
              ),
            ],
          ),
          const Divider(height: 24),
          DropdownButtonFormField<GuruModel>(
            initialValue: _selectedGuru,
            hint: Text(
              _isLoadingData ? 'Memuat daftar guru...' : 'Pilih Pegawai / Guru',
            ),
            decoration: const InputDecoration(
              labelText: 'Pilih Pegawai / Guru',
              border: OutlineInputBorder(),
            ),
            items: _daftarGuru.map((g) {
              return DropdownMenuItem(
                value: g,
                child: Text(
                  '${g.nip} - ${g.namaLengkap} (${g.golongan} - ${g.jenjang})',
                ),
              );
            }).toList(),
            onChanged: _onPilihGuru,
          ),
          const SizedBox(height: 16),

          // =================================================================
          // FORM MODE 0: INPUT PENILAIAN KINERJA TAHUNAN
          // =================================================================
          if (_modeInput == 0) ...[
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<int>(
                    initialValue: _tahunPenilaian,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Tahun Penilaian',
                      border: OutlineInputBorder(),
                    ),
                    items: _daftarTahun.map((t) {
                      int bulanTerpakai = 0;
                      if (_selectedGuru != null) {
                        for (final r in _riwayatGuruTerpilih.where(
                          (item) => item.tahun == t,
                        )) {
                          bulanTerpakai += _opsiPeriodik[r.periodik] ?? 12;
                        }
                      }
                      final penuh = bulanTerpakai >= 12;
                      String labelTahun = 'Tahun $t';
                      if (penuh) {
                        labelTahun = '$t (Terkunci ✓)';
                      } else if (bulanTerpakai > 0) {
                        labelTahun = '$t ($bulanTerpakai/12 Bln)';
                      }

                      return DropdownMenuItem(
                        value: t,
                        child: Text(
                          labelTahun,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: penuh
                                ? Colors.grey
                                : (bulanTerpakai > 0
                                      ? const Color(0xFF1D4ED8)
                                      : Colors.black87),
                            fontWeight: bulanTerpakai > 0 && !penuh
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _tahunPenilaian = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _predikat,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Predikat Kinerja',
                      border: OutlineInputBorder(),
                    ),
                    items: _persentasePredikat.keys
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(
                              '$p (${(_persentasePredikat[p]! * 100).toInt()}%)',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _predikat = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _periodikTerpilih,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Periodik (Bulan)',
                      border: OutlineInputBorder(),
                    ),
                    items: _opsiPeriodik.keys
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text('$p (${_opsiPeriodik[p]} Bln)'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _periodikTerpilih = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: terkunci
                    ? Colors.orange.shade50
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: terkunci
                      ? Colors.orange.shade300
                      : const Color(0xFFBFDBFE),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    terkunci
                        ? 'Penilaian Tahun $_tahunPenilaian sudah tercatat (Mencegah input ganda)'
                        : 'Tahun $_tahunPenilaian • Koefisien Tahunan: $_koefisienTahunan AK/Tahun',
                    style: TextStyle(
                      color: terkunci ? Colors.orange.shade900 : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    terkunci
                        ? 'TERKUNCI'
                        : 'Tambahan AK: +${_hasilPerhitunganAk.toStringAsFixed(3)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: terkunci
                          ? Colors.orange.shade900
                          : const Color(0xFF1D4ED8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: (_isSaving || terkunci || _selectedGuru == null)
                  ? null
                  : _simpanNilaiKinerja,
              icon: Icon(terkunci ? Icons.lock : Icons.save),
              label: Text(
                _isSaving
                    ? 'Menyimpan...'
                    : terkunci
                    ? 'Tahun $_tahunPenilaian Terkunci (Sudah Diinput)'
                    : 'Simpan & Tambahkan ke Saldo AK',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: terkunci
                    ? Colors.grey
                    : const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ] else ...[
            // =================================================================
            // FORM MODE 1: INPUT AK PENINGKATAN PENDIDIKAN (S2 / S3 -> BARIS 5)
            // =================================================================
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField(
                    initialValue: _jenjangPendidikan,
                    decoration: const InputDecoration(
                      labelText: 'Jenjang Pendidikan Baru',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Magister (S2)', 'Doktor (S3)']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _jenjangPendidikan = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _akPendidikanCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText:
                          'Besaran AK Pendidikan (25% Kebutuhan Pangkat)',
                      helperText:
                          'Otomatis 25% dari Target Pangkat guru terpilih',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                // Contoh meletakkan Dropdown Tahun di dalam Row bersama Jenjang & Besaran AK
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _tahunPendidikan,
                    decoration: const InputDecoration(
                      labelText: 'Tahun Perolehan Ijazah',
                      border: OutlineInputBorder(),
                    ),
                    items: _daftarTahun.map((tahun) {
                      return DropdownMenuItem<int>(
                        value: tahun,
                        child: Text(tahun.toString()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _tahunPendidikan = val);
                      }
                    },
                  ),
                ),
              ],
            ),
            if (_selectedGuru != null) ...[
              const SizedBox(height: 12),
              Text(
                'AK Pendidikan tercatat saat ini: ${_selectedGuru!.akPendidikan.toStringAsFixed(3)}',
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: (_isSaving || _selectedGuru == null)
                  ? null
                  : _simpanAkPendidikan,
              icon: const Icon(Icons.school),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan AK Peningkatan Pendidikan',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ],
          // Daftar Riwayat Penilaian Guru Terpilih
          if (_selectedGuru != null) ...[
            const Divider(height: 36),
            Text(
              'Riwayat Penilaian Kinerja: ${_selectedGuru!.namaLengkap}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 10),
            if (riwayatGuru.isEmpty)
              const Text(
                'Belum ada riwayat penilaian tahunan yang diinput.',
                style: TextStyle(color: Colors.black54),
              )
            else
              DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF8FAFC),
                ),
                columns: const [
                  DataColumn(label: Text('Tahun')),
                  DataColumn(label: Text('Periodik')),
                  DataColumn(label: Text('Predikat')),
                  DataColumn(label: Text('Persentase')),
                  DataColumn(label: Text('Koefisien')),
                  DataColumn(label: Text('AK Didapat')),
                ],
                rows: riwayatGuru.map((r) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          '${r.tahun}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(r.periodik)),
                      DataCell(Text(r.predikat)),
                      DataCell(Text(r.persentase)),
                      DataCell(Text(r.koefisien.toStringAsFixed(3))),
                      DataCell(
                        Text(
                          r.akDidapat.toStringAsFixed(3),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
          ],
        ],
      ),
    );
  }
}
