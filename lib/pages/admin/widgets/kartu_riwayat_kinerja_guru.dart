import 'package:flutter/material.dart';
import '../../../models/riwayat_kinerja_model.dart';

class KartuRiwayatKinerjaGuru extends StatelessWidget {
  final List<RiwayatKinerjaModel> riwayatPribadi;
  final bool isLoading;

  const KartuRiwayatKinerjaGuru({
    super.key,
    required this.riwayatPribadi,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Penilaian Kinerja Tahunan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (riwayatPribadi.isEmpty)
              const Text(
                'Belum ada riwayat penilaian kinerja tahunan.',
                style: TextStyle(color: Colors.black54),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF8FAFC),
                  ),
                  columns: const [
                    DataColumn(label: Text('Tahun', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Periodik', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Predikat', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Persentase', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Koefisien', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('AK Didapat', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: riwayatPribadi.map((r) {
                    return DataRow(
                      cells: [
                        DataCell(Text('${r.tahun}', style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(r.periodik)),
                        DataCell(Text(r.predikat)),
                        DataCell(Text(r.persentase)),
                        DataCell(Text(r.koefisien.toStringAsFixed(3))),
                        DataCell(Text(r.akDidapat.toStringAsFixed(3), style: const TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
