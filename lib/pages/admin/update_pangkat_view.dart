import 'package:flutter/material.dart';
import '../../models/guru_model.dart';
import '../../services/database_service.dart';

class UpdatePangkatView extends StatefulWidget {
  const UpdatePangkatView({super.key});

  @override
  State<UpdatePangkatView> createState() => _UpdatePangkatViewState();
}

class _UpdatePangkatViewState extends State<UpdatePangkatView> {
  List<GuruModel> _daftarGuru = [];
  GuruModel? _selectedGuru;

  String _golonganBaru = 'III/b';
  final _jenjangBaruController = TextEditingController();
  final _tmtBaruController = TextEditingController();
  final _targetAkBaruController = TextEditingController(text: '50');
  bool _resetAk = false;
  bool _isSaving = false;
  bool _isLoading = true;

  static const List<String> _urutanGolongan = [
    'III/a',
    'III/b',
    'III/c',
    'III/d',
    'IV/a',
    'IV/b',
    'IV/c',
    'IV/d',
    'IV/e',
  ];

  @override
  void initState() {
    super.initState();
    _fetchGuru();
  }

  @override
  void dispose() {
    _jenjangBaruController.dispose();
    _tmtBaruController.dispose();
    _targetAkBaruController.dispose();
    super.dispose();
  }

  Future<void> _fetchGuru() async {
    setState(() => _isLoading = true);
    try {
      final data = await DatabaseService.getAllGuru();
      if (mounted) {
        setState(() {
          _daftarGuru = data;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getNextGolongan(String currentGol) {
    final idx = _urutanGolongan.indexOf(currentGol.trim());
    if (idx != -1 && idx < _urutanGolongan.length - 1) {
      return _urutanGolongan[idx + 1];
    }
    return currentGol;
  }

  String _getJenjangByGolongan(String gol) {
    if (gol == 'III/a' || gol == 'III/b') return 'Guru Ahli Pertama';
    if (gol == 'III/c' || gol == 'III/d') return 'Guru Ahli Muda';
    if (gol == 'IV/a' || gol == 'IV/b' || gol == 'IV/c') return 'Guru Ahli Madya';
    return 'Guru Ahli Utama';
  }

  double _getTargetAkByGolongan(String gol) {
    if (gol == 'III/a' || gol == 'III/b') return 50.0;
    if (gol == 'III/c' || gol == 'III/d') return 100.0;
    if (gol == 'IV/a' || gol == 'IV/b' || gol == 'IV/c') return 150.0;
    return 200.0;
  }

  void _terapkanOtomatisasiPangkat(GuruModel guru, String golBaru) {
    final jenjangLama = guru.jenjang.trim();
    final jenjangBaru = _getJenjangByGolongan(golBaru);
    final targetAk = _getTargetAkByGolongan(golBaru);

    _golonganBaru = golBaru;
    _jenjangBaruController.text = jenjangBaru;
    _targetAkBaruController.text = targetAk.toStringAsFixed(0);
    // Otomatis centang reset jika terjadi kenaikan jenjang jabatan
    _resetAk = (jenjangLama != jenjangBaru);
  }

  Future<void> _simpanPangkat() async {
    if (_selectedGuru == null) return;
    setState(() => _isSaving = true);

    final res = await DatabaseService.updateKenaikanPangkat(
      nip: _selectedGuru!.nip,
      golonganBaru: _golonganBaru,
      jenjangBaru: _jenjangBaruController.text.trim(),
      tmtBaru: _tmtBaruController.text.trim(),
      targetAkBaru: double.tryParse(_targetAkBaruController.text) ?? 100.0,
      resetAk: _resetAk,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Pangkat diperbarui'),
        backgroundColor: res['status'] == 'success' ? Colors.green : Colors.red,
      ),
    );

    if (res['status'] == 'success') {
      _tmtBaruController.clear();
      _selectedGuru = null;
      _fetchGuru();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Kenaikan Pangkat / Jenjang Jabatan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const Divider(height: 24),
          DropdownButtonFormField<GuruModel>(
            initialValue: _selectedGuru,
            hint: Text(_isLoading ? 'Memuat daftar guru...' : 'Pilih Guru'),
            decoration: const InputDecoration(
              labelText: 'Pilih Guru',
              border: OutlineInputBorder(),
            ),
            items: _daftarGuru.map((g) {
              return DropdownMenuItem(
                value: g,
                child: Text('${g.namaLengkap} (${g.golongan} - ${g.jenjang})'),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedGuru = val;
                if (val != null) {
                  final nextGol = _getNextGolongan(val.golongan);
                  _terapkanOtomatisasiPangkat(val, nextGol);
                }
              });
            },
          ),
          if (_selectedGuru != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                'Pangkat Saat Ini: ${_selectedGuru!.golongan} (${_selectedGuru!.jenjang})  →  '
                'Otomatis Naik ke: $_golonganBaru (${_jenjangBaruController.text})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _golonganBaru,
                  decoration: const InputDecoration(
                    labelText: 'Golongan Baru (Otomatis)',
                    border: OutlineInputBorder(),
                  ),
                  items: _urutanGolongan.map((gol) {
                    return DropdownMenuItem(value: gol, child: Text(gol));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null && _selectedGuru != null) {
                      setState(() => _terapkanOtomatisasiPangkat(_selectedGuru!, val));
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _jenjangBaruController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Jenjang Baru (Otomatis)',
                    filled: true,
                    fillColor: Color(0xFFF8FAFC),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tmtBaruController,
                  decoration: const InputDecoration(
                    labelText: 'TMT Golongan Baru (misal: 01-04-2026)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _targetAkBaruController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target AK Berikutnya (Otomatis: 50 / 100 / 150)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _resetAk,
            onChanged: (val) => setState(() => _resetAk = val ?? false),
            title: const Text(
              'Reset Total Angka Kredit menjadi 0 (otomatis aktif saat naik jenjang jabatan)',
            ),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: (_isSaving || _selectedGuru == null) ? null : _simpanPangkat,
            icon: const Icon(Icons.upgrade),
            label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Perubahan Pangkat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
