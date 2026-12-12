import 'package:flutter/material.dart';

import '../../models/guru_model.dart';
import '../../services/database_service.dart';

class TambahGuruView extends StatefulWidget {
  const TambahGuruView({super.key});

  @override
  State<TambahGuruView> createState() => _TambahGuruViewState();
}

class _TambahGuruViewState extends State<TambahGuruView> {
  final _formKey = GlobalKey<FormState>();
  final _nipCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _karpegCtrl = TextEditingController();
  final _ttlCtrl = TextEditingController();
  String _jenisKelamin = 'Laki-laki';
  String _golongan = 'III/a';
  String _jenjang = 'Guru Ahli Pertama';
  final _tmtGolCtrl = TextEditingController();
  final _jabatanTmtCtrl = TextEditingController();

  final _akIntegrasiCtrl = TextEditingController(text: '0');
  final _akAwalCtrl = TextEditingController(text: '0');
  final _akPendidikanCtrl = TextEditingController(text: '0');
  final _tahunPendidikanCtrl = TextEditingController();
  final _targetAkCtrl = TextEditingController(text: '50');
  bool _isSaving = false;

  void _onGolonganChanged(String gol) {
    setState(() {
      _golongan = gol;
      if (gol == 'III/a' || gol == 'III/b') {
        _jenjang = 'Guru Ahli Pertama';
        _targetAkCtrl.text = '50';
      } else if (gol == 'III/c' || gol == 'III/d') {
        _jenjang = 'Guru Ahli Muda';
        _targetAkCtrl.text = '100';
      } else {
        _jenjang = 'Guru Ahli Madya';
        _targetAkCtrl.text = '150';
      }
    });
  }

  double _parseAngka(String raw) {
    return double.tryParse(raw.trim().replaceAll(',', '.')) ?? 0.0;
  }

  Future<void> _simpanGuru() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final guruBaru = GuruModel(
      nip: _nipCtrl.text.trim(),
      namaLengkap: _namaCtrl.text.trim(),
      noKarpeg: _karpegCtrl.text.trim(),
      tempatTglLahir: _ttlCtrl.text.trim(),
      jenisKelamin: _jenisKelamin,
      golongan: _golongan,
      jenjang: _jenjang,
      tmtGolongan: _tmtGolCtrl.text.trim(),
      jabatanTmt: _jabatanTmtCtrl.text.trim(),
      akIntegrasi: _parseAngka(_akIntegrasiCtrl.text),
      totalAk: _parseAngka(_akAwalCtrl.text),
      akPendidikan: _parseAngka(_akPendidikanCtrl.text),
      tahunAkPendidikan: _tahunPendidikanCtrl.text.trim(),
      targetAk: _parseAngka(_targetAkCtrl.text) == 0
          ? 50.0
          : _parseAngka(_targetAkCtrl.text),
    );

    final res = await DatabaseService.tambahGuru(guruBaru);
    setState(() => _isSaving = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Data berhasil disimpan'),
        backgroundColor: res['status'] == 'success' ? Colors.green : Colors.red,
      ),
    );
    if (res['status'] == 'success') {
      _nipCtrl.clear();
      _namaCtrl.clear();
      _karpegCtrl.clear();
      _ttlCtrl.clear();
      _tmtGolCtrl.clear();
      _jabatanTmtCtrl.clear();
      _akIntegrasiCtrl.text = '0';
      _akAwalCtrl.text = '0';
      _akPendidikanCtrl.text = '0';
      _tahunPendidikanCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah Data Master Guru Baru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nipCtrl,
                    decoration: const InputDecoration(
                      labelText: 'NIP (18 Digit)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap & Gelar',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _karpegCtrl,
                    decoration: const InputDecoration(
                      labelText: 'No. Seri KARPEG',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _ttlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tempat, Tanggal Lahir',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _jenisKelamin,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Kelamin',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Laki-laki', 'Perempuan']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _jenisKelamin = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _golongan,
                    decoration: const InputDecoration(
                      labelText: 'Pangkat / Golongan',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              'III/a',
                              'III/b',
                              'III/c',
                              'III/d',
                              'IV/a',
                              'IV/b',
                              'IV/c',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (v) => _onGolonganChanged(v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _jenjang,
                    decoration: const InputDecoration(
                      labelText: 'Jenjang Jabatan',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              'Guru Ahli Pertama',
                              'Guru Ahli Muda',
                              'Guru Ahli Madya',
                              'Guru Ahli Utama',
                            ]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => _jenjang = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _tmtGolCtrl,
                    decoration: const InputDecoration(
                      labelText: 'TMT Golongan (misal: 01-10-2023)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _jabatanTmtCtrl,
                    decoration: const InputDecoration(
                      labelText: 'TMT Jabatan Fungsional',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Rincian Saldo Angka Kredit Awal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _akIntegrasiCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Saldo AK Integrasi (Baris 3)',
                      helperText: 'Isi 0 jika tidak ada PAK Integrasi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _akAwalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'AK Konversi Awal (Baris 4)',
                      helperText: 'Biasanya 0 untuk input baru',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _akPendidikanCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'AK Pendidikan (Baris 5)',
                      helperText: 'Isi 0 jika belum ada ijazah baru',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _tahunPendidikanCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tahun AK Pendidikan',
                      helperText: 'Kosongkan jika AK Pendidikan 0',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _targetAkCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Target AK Pangkat',
                      helperText: 'Otomatis: 50 / 100 / 150',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _simpanGuru,
              icon: const Icon(Icons.person_add),
              label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Data Guru'),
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
        ),
      ),
    );
  }
}
