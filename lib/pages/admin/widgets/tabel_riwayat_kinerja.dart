import 'package:flutter/material.dart';
import '../../../models/guru_model.dart';
import '../../../models/riwayat_kinerja_model.dart';

class TabelRiwayatKinerja extends StatelessWidget {
  final GuruModel guru;
  final List<RiwayatKinerjaModel> riwayatGuru;

  const TabelRiwayatKinerja({
    super.key,
    required this.guru,
    required this.riwayatGuru,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 36),
        Text(
          'Riwayat Penilaian Kinerja: ${guru.namaLengkap}',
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
    );
  }
}
