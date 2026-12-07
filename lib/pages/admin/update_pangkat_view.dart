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
  final _golonganBaruController = TextEditingController();
  final _jenjangBaruController = TextEditingController();
  final _tmtBaruController = TextEditingController();
  final _targetAkBaruController = TextEditingController(text: '100');
  bool _resetAk = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchGuru();
  }

  Future<void> _fetchGuru() async {
    final data = await DatabaseService.getAllGuru();
    setState(() => _daftarGuru = data);
  }

  Future<void> _simpanPangkat() async {
    if (_selectedGuru == null) return;
    setState(() => _isSaving = true);

    final res = await DatabaseService.postAction({
      'action': 'update_pangkat',
      'nip': _selectedGuru!.nip,
      'golonganBaru': _golonganBaruController.text.trim(),
      'jenjangBaru': _jenjangBaruController.text.trim(),
      'tmtBaru': _tmtBaruController.text.trim(),
      'targetAkBaru': double.tryParse(_targetAkBaruController.text) ?? 100,
      'resetAk': _resetAk,
    });

    setState(() => _isSaving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? 'Pangkat diperbarui')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Kenaikan Pangkat / Jenjang Jabatan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
          ),
          const Divider(height: 24),
          DropdownButtonFormField<GuruModel>(
            initialValue: _selectedGuru,
            decoration: const InputDecoration(labelText: 'Pilih Guru', border: OutlineInputBorder()),
            items: _daftarGuru.map((g) {
              return DropdownMenuItem(value: g, child: Text('${g.namaLengkap} (${g.golongan} - ${g.jenjang})'));
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedGuru = val;
                if (val != null) {
                  _golonganBaruController.text = val.golongan;
                  _jenjangBaruController.text = val.jenjang;
                }
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _golonganBaruController,
                  decoration: const InputDecoration(labelText: 'Golongan Baru (misal: III/d)', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _jenjangBaruController,
                  decoration: const InputDecoration(labelText: 'Jenjang Baru (misal: Guru Muda)', border: OutlineInputBorder()),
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
                  decoration: const InputDecoration(labelText: 'TMT Golongan Baru (misal: 01-04-2026)', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _targetAkBaruController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Target AK Berikutnya (100 / 200)', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            value: _resetAk,
            onChanged: (val) => setState(() => _resetAk = val ?? false),
            title: const Text('Reset Total Angka Kredit menjadi 0 (khusus kenaikan jenjang jabatan)'),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _simpanPangkat,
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
