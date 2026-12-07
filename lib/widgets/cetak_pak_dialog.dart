import 'package:flutter/material.dart';
import '../models/guru_model.dart';
import '../models/riwayat_kinerja_model.dart';

class CetakPakResult {
  final bool isTte;
  final String nomorUrut;
  final DateTime tanggalSurat;
  final List<RiwayatKinerjaModel> riwayatTerpilih;

  CetakPakResult({
    required this.isTte,
    required this.nomorUrut,
    required this.tanggalSurat,
    required this.riwayatTerpilih,
  });
}

class CetakPakDialog extends StatefulWidget {
  final GuruModel guru;
  final List<RiwayatKinerjaModel> semuaRiwayatGuru;

  const CetakPakDialog({
    super.key,
    required this.guru,
    required this.semuaRiwayatGuru,
  });

  static Future<CetakPakResult?> show(
    BuildContext context,
    GuruModel guru,
    List<RiwayatKinerjaModel> riwayatGuru,
  ) {
    return showDialog<CetakPakResult>(
      context: context,
      builder: (_) => CetakPakDialog(guru: guru, semuaRiwayatGuru: riwayatGuru),
    );
  }

  @override
  State<CetakPakDialog> createState() => _CetakPakDialogState();
}

class _CetakPakDialogState extends State<CetakPakDialog> {
  final _nomorCtrl = TextEditingController(text: '001');
  DateTime _selectedDate = DateTime.now();
  late int _batasIndexRiwayat; // Menyimpan indeks terakhir riwayat yang dicetak

  @override
  void initState() {
    super.initState();
    // Default mencetak sampai riwayat paling akhir
    _batasIndexRiwayat = widget.semuaRiwayatGuru.isEmpty ? -1 : widget.semuaRiwayatGuru.length - 1;
  }

  @override
  void dispose() {
    _nomorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const romawiList = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];
    final bulanRomawi = romawiList[_selectedDate.month - 1];
    final rawInput = _nomorCtrl.text.trim().isEmpty ? '001' : _nomorCtrl.text.trim();
    final angkaAwal = int.tryParse(rawInput) ?? 1;
    final panjangDigit = rawInput.length < 3 ? 3 : rawInput.length;

    final u1 = angkaAwal.toString().padLeft(panjangDigit, '0');
    final u2 = (angkaAwal + 1).toString().padLeft(panjangDigit, '0');
    final u3 = (angkaAwal + 2).toString().padLeft(panjangDigit, '0');

    final suffix = '/KPG.03.03/SMAN1LBG-CADISDIKWIL.VI/$bulanRomawi/${_selectedDate.year}';
    final previewNomor = '1. Konversi  : $u1$suffix\n2. Akumulasi : $u2$suffix\n3. Penetapan : $u3$suffix';

    return AlertDialog(
      title: Text('Cetak PAK - ${widget.guru.namaLengkap}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pilihan Cetak Sampai Riwayat Tertentu
            if (widget.semuaRiwayatGuru.isNotEmpty) ...[
              DropdownButtonFormField<int>(
                initialValue: _batasIndexRiwayat,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Cetak PAK Sampai Periode Riwayat',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: List.generate(widget.semuaRiwayatGuru.length, (i) {
                  final r = widget.semuaRiwayatGuru[i];
                  final isTerakhir = i == widget.semuaRiwayatGuru.length - 1;
                  return DropdownMenuItem(
                    value: i,
                    child: Text(
                      isTerakhir
                          ? 's.d. ${r.tahun} (${r.periodik}) - Terakhir'
                          : 's.d. ${r.tahun} (${r.periodik}) - Cetak Ulang Riwayat',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }),
                onChanged: (val) => setState(() => _batasIndexRiwayat = val!),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _nomorCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nomor Urut Surat Awal (misal: 001)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Penetapan Surat',
                  border: OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                  '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Pratinjau Nomor Berurutan:\n$previewNomor',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            final riwayatDipilih = _batasIndexRiwayat >= 0
                ? widget.semuaRiwayatGuru.sublist(0, _batasIndexRiwayat + 1)
                : <RiwayatKinerjaModel>[];
            Navigator.pop(
              context,
              CetakPakResult(
                isTte: false,
                nomorUrut: rawInput,
                tanggalSurat: _selectedDate,
                riwayatTerpilih: riwayatDipilih,
              ),
            );
          },
          icon: const Icon(Icons.draw),
          label: const Text('Cetak Manual'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            final riwayatDipilih = _batasIndexRiwayat >= 0
                ? widget.semuaRiwayatGuru.sublist(0, _batasIndexRiwayat + 1)
                : <RiwayatKinerjaModel>[];
            Navigator.pop(
              context,
              CetakPakResult(
                isTte: true,
                nomorUrut: rawInput,
                tanggalSurat: _selectedDate,
                riwayatTerpilih: riwayatDipilih,
              ),
            );
          },
          icon: const Icon(Icons.verified_user),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1D4ED8),
            foregroundColor: Colors.white,
          ),
          label: const Text('Cetak TTE'),
        ),
      ],
    );
  }
}
