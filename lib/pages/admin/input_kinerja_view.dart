import 'package:flutter/material.dart';

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import '../../services/database_service.dart';
import 'widgets/form_ak_pendidikan.dart';
import 'widgets/form_kinerja_tahunan.dart';
import 'widgets/tabel_riwayat_kinerja.dart';

class InputKinerjaView extends StatefulWidget {
  const InputKinerjaView({super.key});

  @override
  State<InputKinerjaView> createState() => _InputKinerjaViewState();
}

class _InputKinerjaViewState extends State<InputKinerjaView> {
  int _modeInput = 0; // 0 = Kinerja Tahunan, 1 = Pendidikan (S2/S3)
  List<GuruModel> _daftarGuru = [];
  List<RiwayatKinerjaModel> _semuaRiwayat = [];
  GuruModel? _selectedGuru;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoadingData = true);
    try {
      final allData = await DatabaseService.fetchAllData();
      if (mounted) {
        setState(() {
          _daftarGuru = allData.daftarGuru;
          _semuaRiwayat = allData.daftarRiwayat;
          if (_selectedGuru != null) {
            _selectedGuru = _daftarGuru.firstWhere(
              (g) => g.nip == _selectedGuru!.nip,
              orElse: () => _selectedGuru!,
            );
          }
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  List<RiwayatKinerjaModel> get _riwayatGuruTerpilih {
    if (_selectedGuru == null) return [];
    final list =
        _semuaRiwayat.where((r) => r.nip == _selectedGuru!.nip).toList();
    list.sort((a, b) => a.tahun.compareTo(b.tahun));
    return list;
  }

  @override
  Widget build(BuildContext context) {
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
            onChanged: (val) => setState(() => _selectedGuru = val),
          ),
          const SizedBox(height: 16),

          if (_modeInput == 0)
            FormKinerjaTahunan(
              selectedGuru: _selectedGuru,
              riwayatGuru: _riwayatGuruTerpilih,
              onSuccessSave: _fetchInitialData,
            )
          else
            FormAkPendidikan(
              selectedGuru: _selectedGuru,
              onSuccessSave: _fetchInitialData,
            ),

          if (_selectedGuru != null)
            TabelRiwayatKinerja(
              guru: _selectedGuru!,
              riwayatGuru: _riwayatGuruTerpilih,
            ),
        ],
      ),
    );
  }
}
