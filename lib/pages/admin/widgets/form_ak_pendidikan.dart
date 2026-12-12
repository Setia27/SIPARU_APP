import 'package:flutter/material.dart';
import '../../../models/guru_model.dart';
import '../../../services/database_service.dart';

class FormAkPendidikan extends StatefulWidget {
  final GuruModel? selectedGuru;
  final VoidCallback onSuccessSave;

  const FormAkPendidikan({
    super.key,
    required this.selectedGuru,
    required this.onSuccessSave,
  });

  @override
  State<FormAkPendidikan> createState() => _FormAkPendidikanState();
}

class _FormAkPendidikanState extends State<FormAkPendidikan> {
  String _jenjangPendidikan = 'Magister (S2)';
  int _tahunPendidikan = DateTime.now().year;
  final _akPendidikanCtrl = TextEditingController(text: '37.500');
  bool _isSaving = false;

  final List<int> _daftarTahun = List.generate(10, (i) => 2023 + i);

  @override
  void didUpdateWidget(covariant FormAkPendidikan oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedGuru != null &&
        widget.selectedGuru?.nip != oldWidget.selectedGuru?.nip) {
      final ak25Persen = widget.selectedGuru!.targetAk * 0.25;
      _akPendidikanCtrl.text = ak25Persen.toStringAsFixed(3);
    }
  }

  @override
  void dispose() {
    _akPendidikanCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpanAkPendidikan() async {
    if (widget.selectedGuru == null) return;
    final nilaiAk = double.tryParse(
          _akPendidikanCtrl.text.trim().replaceAll(',', '.'),
        ) ??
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
      nip: widget.selectedGuru!.nip,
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
      widget.onSuccessSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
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
                  labelText: 'Besaran AK Pendidikan (25% Target)',
                  helperText: 'Otomatis 25% dari Target Pangkat',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 16),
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
                  if (val != null) setState(() => _tahunPendidikan = val);
                },
              ),
            ),
          ],
        ),
        if (widget.selectedGuru != null) ...[
          const SizedBox(height: 12),
          Text(
            'AK Pendidikan tercatat saat ini: ${widget.selectedGuru!.akPendidikan.toStringAsFixed(3)} '
            '${widget.selectedGuru!.tahunAkPendidikan.isNotEmpty ? "(Tahun ${widget.selectedGuru!.tahunAkPendidikan})" : ""}',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: (_isSaving || widget.selectedGuru == null)
              ? null
              : _simpanAkPendidikan,
          icon: const Icon(Icons.school),
          label: Text(
            _isSaving ? 'Menyimpan...' : 'Simpan AK Peningkatan Pendidikan',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1D4ED8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }
}