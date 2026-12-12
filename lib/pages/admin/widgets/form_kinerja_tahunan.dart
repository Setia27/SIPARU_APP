import 'package:flutter/material.dart';

import '../../../models/guru_model.dart';
import '../../../models/riwayat_kinerja_model.dart';
import '../../../services/database_service.dart';

class FormKinerjaTahunan extends StatefulWidget {
  final GuruModel? selectedGuru;
  final List<RiwayatKinerjaModel> riwayatGuru;
  final VoidCallback onSuccessSave;

  const FormKinerjaTahunan({
    super.key,
    required this.selectedGuru,
    required this.riwayatGuru,
    required this.onSuccessSave,
  });

  @override
  State<FormKinerjaTahunan> createState() => _FormKinerjaTahunanState();
}

class _FormKinerjaTahunanState extends State<FormKinerjaTahunan> {
  int _tahunPenilaian = 2023;
  String _predikat = 'Baik';
  int _bulanMulai = 1; // 1 = Januari
  int _bulanSelesai = 12; // 12 = Desember
  bool _isSaving = false;

  final List<int> _daftarTahun = List.generate(10, (i) => 2023 + i);

  final List<String> _namaBulan = const [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final Map<String, double> _persentasePredikat = const {
    'Sangat Baik': 1.50,
    'Baik': 1.00,
    'Butuh Perbaikan': 0.75,
    'Kurang': 0.50,
    'Sangat Kurang': 0.25,
  };

  double get _koefisienTahunan {
    final jenjang = widget.selectedGuru?.jenjang ?? '';
    if (jenjang.contains('Muda')) return 25.0;
    if (jenjang.contains('Madya')) return 37.5;
    if (jenjang.contains('Utama')) return 50.0;
    return 12.5;
  }

  int get _jumlahBulanDipilih =>
      (_bulanSelesai >= _bulanMulai) ? (_bulanSelesai - _bulanMulai + 1) : 1;

  String get _labelPeriodik {
    if (_bulanMulai == _bulanSelesai) {
      return _namaBulan[_bulanMulai - 1];
    }
    return '${_namaBulan[_bulanMulai - 1]}-${_namaBulan[_bulanSelesai - 1]}';
  }

  // Menghitung jumlah bulan dari teks periodik riwayat (mendukung format lama & baru)
  int _hitungBulanDariTeks(String periodik) {
    final bersih = periodik.split('(').first.trim();
    if (!bersih.contains('-')) {
      return _namaBulan.contains(bersih) ? 1 : 12;
    }
    final parts = bersih.split('-');
    if (parts.length == 2) {
      final idxAwal = _namaBulan.indexOf(parts[0].trim());
      final idxAkhir = _namaBulan.indexOf(parts[1].trim());
      if (idxAwal != -1 && idxAkhir != -1 && idxAkhir >= idxAwal) {
        return (idxAkhir - idxAwal) + 1;
      }
    }
    return 12;
  }

  int _totalBulanTerpakaiPadaTahun(int tahun) {
    if (widget.selectedGuru == null) return 0;
    int total = 0;
    for (final r in widget.riwayatGuru.where((item) => item.tahun == tahun)) {
      total += _hitungBulanDariTeks(r.periodik);
    }
    return total;
  }

  bool get _isTahunTerkunci {
    if (widget.selectedGuru == null) return false;
    final riwayatTahunIni = widget.riwayatGuru.where(
      (r) => r.tahun == _tahunPenilaian,
    );

    final sudahAdaPeriodikSama = riwayatTahunIni.any(
      (r) => r.periodik.startsWith(_labelPeriodik),
    );
    final terpakai = _totalBulanTerpakaiPadaTahun(_tahunPenilaian);
    final melebihi12Bulan = (terpakai + _jumlahBulanDipilih) > 12;

    return sudahAdaPeriodikSama || melebihi12Bulan;
  }

  double get _hasilPerhitunganAk {
    final persen = _persentasePredikat[_predikat] ?? 1.0;
    return (_jumlahBulanDipilih / 12.0) * _koefisienTahunan * persen;
  }

  Future<void> _simpanNilaiKinerja() async {
    if (widget.selectedGuru == null || _isTahunTerkunci) return;
    setState(() => _isSaving = true);

    final int persenInt = ((_persentasePredikat[_predikat] ?? 1.0) * 100)
        .toInt();

    final res = await DatabaseService.updateAngkaKredit(
      nip: widget.selectedGuru!.nip,
      namaLengkap: widget.selectedGuru!.namaLengkap,
      tahun: _tahunPenilaian,
      bulan:
          _labelPeriodik, // Contoh: "Agustus-Desember" atau "Januari-Desember"
      predikat: _predikat.toUpperCase(),
      persentase: '$persenInt%',
      koefisien: _koefisienTahunan,
      tambahanAk: _hasilPerhitunganAk,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Selesai'),
        backgroundColor: res['status'] == 'success' ? Colors.green : Colors.red,
      ),
    );

    if (res['status'] == 'success') {
      widget.onSuccessSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final terkunci = _isTahunTerkunci;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris 1: Tahun Penilaian & Predikat Kinerja
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _tahunPenilaian,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Tahun Penilaian',
                  border: OutlineInputBorder(),
                ),
                items: _daftarTahun.map((t) {
                  final bulanTerpakai = _totalBulanTerpakaiPadaTahun(t);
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
          ],
        ),
        const SizedBox(height: 16),

        // Baris 2: Rentang Bulan Fleksibel (Dari Bulan - Sampai Bulan)
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _bulanMulai,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Dari Bulan',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(12, (i) {
                  final bulanKe = i + 1;
                  return DropdownMenuItem(
                    value: bulanKe,
                    child: Text(_namaBulan[i]),
                  );
                }),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _bulanMulai = val;
                      if (_bulanSelesai < _bulanMulai) {
                        _bulanSelesai = _bulanMulai;
                      }
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _bulanSelesai,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Sampai Bulan',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(12, (i) {
                  final bulanKe = i + 1;
                  final valid = bulanKe >= _bulanMulai;
                  return DropdownMenuItem(
                    value: bulanKe,
                    enabled: valid,
                    child: Text(
                      _namaBulan[i],
                      style: TextStyle(
                        color: valid ? Colors.black87 : Colors.grey.shade400,
                      ),
                    ),
                  );
                }),
                onChanged: (val) {
                  if (val != null && val >= _bulanMulai) {
                    setState(() => _bulanSelesai = val);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Banner Ringkasan Kalkulasi
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: terkunci ? Colors.orange.shade50 : const Color(0xFFEFF6FF),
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
              Expanded(
                child: Text(
                  terkunci
                      ? 'Periode $_labelPeriodik ($_jumlahBulanDipilih Bln) Tahun $_tahunPenilaian melebihi batas 12 bulan atau sudah tercatat'
                      : 'Tahun $_tahunPenilaian • $_labelPeriodik ($_jumlahBulanDipilih Bln) • Koefisien: $_koefisienTahunan AK/Thn',
                  style: TextStyle(
                    color: terkunci ? Colors.orange.shade900 : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
          onPressed: (_isSaving || terkunci || widget.selectedGuru == null)
              ? null
              : _simpanNilaiKinerja,
          icon: Icon(terkunci ? Icons.lock : Icons.save),
          label: Text(
            _isSaving
                ? 'Menyimpan...'
                : terkunci
                ? 'Periode Terkunci (Sudah Diinput / Penuh)'
                : 'Simpan & Tambahkan ke Saldo AK',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: terkunci ? Colors.grey : const Color(0xFF1D4ED8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }
}
