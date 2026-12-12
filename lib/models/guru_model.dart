class GuruModel {
  final String nip;
  final String namaLengkap;
  final String noKarpeg;
  final String tempatTglLahir;
  final String jenisKelamin;
  final String golongan;
  final String jenjang;
  final String tmtGolongan;
  final String jabatanTmt;
  final double akIntegrasi;  // Kolom N: Baris 3 PDF (AK Penyesuaian / Integrasi)
  final double totalAk;      // Kolom J: Baris 4 PDF (AK Konversi Tahunan)
  final double akPendidikan;
  final String tahunAkPendidikan; // Kolom O: Baris 5 PDF (AK Peningkatan Pendidikan)
  final double targetAk;     // Kolom K: Target kenaikan pangkat murni (50 / 100 / 150)
  final String password;
  final String linkPdfTerakhir;

  GuruModel({
    required this.nip,
    required this.namaLengkap,
    required this.noKarpeg,
    required this.tempatTglLahir,
    required this.jenisKelamin,
    required this.golongan,
    required this.jenjang,
    required this.tmtGolongan,
    required this.jabatanTmt,
    this.akIntegrasi = 0.0,
    required this.totalAk,
    this.akPendidikan = 0.0,
    this.tahunAkPendidikan = '',
    required this.targetAk,
    this.password = '',
    this.linkPdfTerakhir = '',
  });

  // Total keseluruhan AK (Integrasi + Konversi + Pendidikan)
  double get akKumulatif => akIntegrasi + totalAk + akPendidikan;

  // Cek apakah guru memiliki kredit integrasi
  bool get hasAkIntegrasi => akIntegrasi > 0;

     // Pengurang rumus kenaikan pangkat (otomatis mendeteksi apakah punya AK Integrasi di semua golongan)
  double get pengurangPangkat {
    if (!hasAkIntegrasi) {
      return targetAk; // Murni dari 0: III/a-b = 50, III/c-d = 100, IV/a-c = 150
    }
    // Jika memiliki AK Integrasi (Kumulatif per Jenjang):
    switch (golongan) {
      case 'III/a':
        return 50.0;
      case 'III/b':
        return 100.0; // Kumulatif Ahli Pertama ke Muda (tertulis 50, pengurang 100)
      case 'III/c':
        return 100.0;
      case 'III/d':
        return 200.0; // Kumulatif Ahli Muda ke Madya (tertulis 100, pengurang 200)
      case 'IV/a':
        return 300.0; // Kumulatif Madya IV/a ke IV/b (tertulis 150, pengurang 300)
      case 'IV/b':
        return 300.0; // Kumulatif Madya IV/b ke IV/c (tertulis 150, pengurang 300)
      case 'IV/c':
        return 450.0; // Kumulatif Madya IV/c ke IV/d Utama (tertulis 150, pengurang 450)
      default:
        return targetAk;
    }
  }
    double get kekuranganAk => (pengurangPangkat - akKumulatif) < 0 ? 0 : (pengurangPangkat - akKumulatif);
  bool get isMemenuhiTarget => akKumulatif >= pengurangPangkat;

  factory GuruModel.fromJson(Map<String, dynamic> json) {
    return GuruModel(
      nip: json['nip']?.toString() ?? '',
      namaLengkap: json['namaLengkap']?.toString() ?? '',
      noKarpeg: json['noKarpeg']?.toString() ?? '',
      tempatTglLahir: json['tempatTglLahir']?.toString() ?? '',
      jenisKelamin: json['jenisKelamin']?.toString() ?? '',
      golongan: json['golongan']?.toString() ?? '',
      jenjang: json['jenjang']?.toString() ?? '',
      tmtGolongan: json['tmtGolongan']?.toString() ?? '',
      jabatanTmt: json['jabatanTmt']?.toString() ?? '',
      akIntegrasi: double.tryParse(json['akIntegrasi']?.toString() ?? '0') ?? 0.0,
      totalAk: double.tryParse(json['totalAk']?.toString() ?? '0') ?? 0.0,
      akPendidikan: double.tryParse(json['akPendidikan']?.toString() ?? '0') ?? 0.0,
      tahunAkPendidikan: json['tahun_ak_pendidikan']?.toString() ?? '',
      targetAk: double.tryParse(json['targetAk']?.toString() ?? '150') ?? 150.0,
      password: json['password']?.toString() ?? '',
      linkPdfTerakhir: json['linkPdfTerakhir']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nip': nip,
        'namaLengkap': namaLengkap,
        'noKarpeg': noKarpeg,
        'tempatTglLahir': tempatTglLahir,
        'jenisKelamin': jenisKelamin,
        'golongan': golongan,
        'jenjang': jenjang,
        'tmtGolongan': tmtGolongan,
        'jabatanTmt': jabatanTmt,
        'akIntegrasi': akIntegrasi,
        'totalAk': totalAk,
        'akPendidikan': akPendidikan,
        'tahun_ak_pendidikan': tahunAkPendidikan,
        'targetAk': targetAk,
        'password': password,
      };
}
