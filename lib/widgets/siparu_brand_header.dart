import 'package:flutter/material.dart';

class SiparuBrandHeader extends StatelessWidget {
  final String subtitle;
  final double logoSize;

  const SiparuBrandHeader({
    super.key,
    this.subtitle = 'SMAN 1 Lembang - Cabang Dinas Pendidikan Wilayah VI',
    this.logoSize = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo_sekolah.png', // Sesuaikan dengan nama file logo sekolah Anda
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Icon(
            Icons.account_balance,
            size: logoSize * 0.85,
            color: const Color(0xFF1D4ED8),
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SIPARU - Sistem Penetapan Angka Kredit Guru',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Colors.black54,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
