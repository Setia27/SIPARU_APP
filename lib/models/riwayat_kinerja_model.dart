class RiwayatKinerjaModel {
  final String nip;
  final String namaLengkap;
  final int tahun;
  final String periodik; // Sekarang menyimpan teks: "Januari-Desember", "Januari-Maret", dst.
  final String predikat;
  final String persentase;
  final double koefisien;
  final double akDidapat;

  RiwayatKinerjaModel({
    required this.nip,
    required this.namaLengkap,
    required this.tahun,
    required this.periodik,
    required this.predikat,
    required this.persentase,
    required this.koefisien,
    required this.akDidapat,
  });

  factory RiwayatKinerjaModel.fromJson(Map<String, dynamic> json) {
    final rawBulan = json['bulan']?.toString().trim() ?? '12';
    return RiwayatKinerjaModel(
      nip: json['nip']?.toString() ?? '',
      namaLengkap: json['namaLengkap']?.toString() ?? '',
      tahun: int.tryParse(json['tahun']?.toString() ?? '0') ?? 0,
      periodik: _konversiKeLabelPeriodik(rawBulan),
      predikat: json['predikat']?.toString() ?? 'BAIK',
      persentase: _formatPersentase(json['persentase']?.toString() ?? '100%'),
      koefisien: double.tryParse(json['koefisien']?.toString() ?? '0') ?? 0.0,
      akDidapat: double.tryParse(json['akDidapat']?.toString() ?? '0') ?? 0.0,
    );
  }

  static String _formatPersentase(String raw) {
  if (raw.contains('%')) return raw;
  final val = double.tryParse(raw);
  if (val != null && val <= 2.0) return '${(val * 100).toInt()}%';
  return raw;
}
  /// Mengubah data lama berupa angka (misal "12", "3", "6") menjadi nama bulan resmi
  static String _konversiKeLabelPeriodik(String raw) {
    switch (raw) {
      case '1':
        return 'Januari';
      case '2':
        return 'Januari-Februari';
      case '3':
        return 'Januari-Maret';
      case '4':
        return 'Januari-April';
      case '5':
        return 'Januari-Mei';
      case '6':
        return 'Januari-Juni';
      case '7':
        return 'Januari-Juli';
      case '8':
        return 'Januari-Agustus';
      case '9':
        return 'Januari-September';
      case '10':
        return 'Januari-Oktober';
      case '11':
        return 'Januari-November';
      case '12':
        return 'Januari-Desember';
      default:
        return raw.isEmpty ? 'Januari-Desember' : raw;
    }
  }
}
