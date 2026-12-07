import 'package:flutter/material.dart';
import '../models/guru_model.dart';

class AkProgressCard extends StatelessWidget {
  final GuruModel guru;
  final double? totalAkOverride;

  const AkProgressCard({
    super.key,
    required this.guru,
    this.totalAkOverride,
  });

  @override
  Widget build(BuildContext context) {
    final double totalAktual = totalAkOverride ?? guru.akKumulatif;
    final double batasPangkat = guru.pengurangPangkat;
    final double rasio = batasPangkat > 0 ? (totalAktual / batasPangkat).clamp(0.0, 1.0) : 0.0;
    final double kekurangan = (batasPangkat - totalAktual) < 0 ? 0.0 : (batasPangkat - totalAktual);
    final bool sudahMemenuhi = totalAktual >= batasPangkat;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progres Capaian Angka Kredit Kenaikan Pangkat',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E3A8A)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sudahMemenuhi ? Colors.green.shade100 : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sudahMemenuhi ? 'Memenuhi Target ✓' : 'Belum Memenuhi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: sudahMemenuhi ? Colors.green.shade800 : Colors.orange.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rasio,
              minHeight: 12,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                sudahMemenuhi ? Colors.green : const Color(0xFF1D4ED8),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Kumulatif: ${totalAktual.toStringAsFixed(3)} / ${batasPangkat.toStringAsFixed(3)} AK',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                sudahMemenuhi
                    ? 'Siap Diusulkan Naik Pangkat'
                    : 'Kurang: ${kekurangan.toStringAsFixed(3)} AK',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: sudahMemenuhi ? Colors.green.shade700 : Colors.orange.shade800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
