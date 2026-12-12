import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/guru_model.dart';

class PdfAssetsBundle {
  final pw.Font? bookmanRegular;
  final pw.Font? bookmanBold;
  final pw.Font? arialRegular;
  final pw.Font? arialBold;
  final pw.MemoryImage? logoJabar;
  final pw.MemoryImage? logoTteKcd;

  PdfAssetsBundle({
    this.bookmanRegular,
    this.bookmanBold,
    this.arialRegular,
    this.arialBold,
    this.logoJabar,
    this.logoTteKcd,
  });
}

class PdfAssetsHelper {
  static PdfAssetsBundle? _cachedAssets;

  static Future<PdfAssetsBundle> loadAssets() async {
    if (_cachedAssets != null) return _cachedAssets!;

    pw.Font? bookmanReg;
    pw.Font? bookmanBold;
    pw.Font? arialReg;
    pw.Font? arialBold;
    pw.MemoryImage? logoJabar;
    pw.MemoryImage? logoTteKcd;

    try {
      bookmanReg = pw.Font.ttf(
        await rootBundle.load('assets/fonts/BOOKOS.TTF'),
      );
      bookmanBold = pw.Font.ttf(
        await rootBundle.load('assets/fonts/BOOKOSB.TTF'),
      );
      arialReg = pw.Font.ttf(await rootBundle.load('assets/fonts/arial.ttf'));
      arialBold = pw.Font.ttf(
        await rootBundle.load('assets/fonts/arialbd.ttf'),
      );
    } catch (_) {}

    try {
      final bytesJabar = await rootBundle.load('assets/images/logo_disdik.png');
      logoJabar = pw.MemoryImage(bytesJabar.buffer.asUint8List());
    } catch (_) {}

    try {
      final bytesTte = await rootBundle.load('assets/images/logo_tte_kcd.png');
      logoTteKcd = pw.MemoryImage(bytesTte.buffer.asUint8List());
    } catch (_) {}

    _cachedAssets = PdfAssetsBundle(
      bookmanRegular: bookmanReg,
      bookmanBold: bookmanBold,
      arialRegular: arialReg,
      arialBold: arialBold,
      logoJabar: logoJabar,
      logoTteKcd: logoTteKcd,
    );
    return _cachedAssets!;
  }

  static String formatTanggalBersih(String raw) {
    if (raw.contains('T')) {
      final dt = DateTime.tryParse(raw)?.toLocal();
      if (dt != null) {
        return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
      }
    }
    return raw;
  }

  static String formatTanggalIndonesia(DateTime dt) {
    const bulanIndo = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${dt.day} ${bulanIndo[dt.month - 1]} ${dt.year}';
  }

  static String getNamaPangkat(String gol) {
    const mapPangkat = {
      'III/a': 'PENATA MUDA',
      'III/b': 'PENATA MUDA TK.I',
      'III/c': 'PENATA',
      'III/d': 'PENATA TK.I',
      'IV/a': 'PEMBINA',
      'IV/b': 'PEMBINA TK.I',
      'IV/c': 'PEMBINA UTAMA MUDA',
      'IV/d': 'PEMBINA UTAMA MADYA',
    };
    return mapPangkat[gol] ?? '';
  }

  static String formatTitleCase(String text) {
    if (text.trim().isEmpty) return text;
    return text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isNotEmpty
              ? '${word[0].toUpperCase()}${word.substring(1)}'
              : '',
        )
        .join(' ');
  }

  static String formatPeriodikPdf(String periodik) {
    final bersih = periodik.split('(').first.trim();
    if (bersih == 'Januari-Desember') {
      return 'Januari s.d Desember';
    }
    if (bersih.contains('-')) {
      return bersih.replaceAll('-', ' - ');
    }
    return bersih;
  }

  static String formatPeriodeTanggalPdf(String periodik, int tahun) {
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final bersih = periodik.split('(').first.trim();
    int bulanAwal = 1;
    int bulanAkhir = 12;

    if (bersih.contains('-')) {
      final parts = bersih.split('-');
      if (parts.length == 2) {
        final idx1 = namaBulan.indexOf(parts[0].trim());
        final idx2 = namaBulan.indexOf(parts[1].trim());
        if (idx1 != -1) bulanAwal = idx1 + 1;
        if (idx2 != -1) bulanAkhir = idx2 + 1;
      }
    } else {
      final idx = namaBulan.indexOf(bersih);
      if (idx != -1) {
        bulanAwal = idx + 1;
        bulanAkhir = idx + 1;
      }
    }

    // Hitung tanggal terakhir pada bulanAkhir (otomatis cek tahun kabisat)
    final int hariTerakhir = DateTime(tahun, bulanAkhir + 1, 0).day;

    final String blnAwalStr = bulanAwal.toString().padLeft(2, '0');
    final String blnAkhirStr = bulanAkhir.toString().padLeft(2, '0');
    final String tglAkhirStr = hariTerakhir.toString().padLeft(2, '0');

    return '01-$blnAwalStr-$tahun s.d $tglAkhirStr-$blnAkhirStr-$tahun';
  }

  // KOP SURAT (Font Arial)
  static pw.Widget buildKopSurat(PdfAssetsBundle assets) {
    final fontReg = assets.arialRegular ?? pw.Font.helvetica();
    final fontBold = assets.arialBold ?? pw.Font.helveticaBold();

    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 2)),
      ),
      child: pw.Row(
        children: [
          if (assets.logoJabar != null)
            pw.Image(assets.logoJabar!, width: 52, height: 60)
          else
            pw.Container(width: 52, height: 60),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(
              children: [
                pw.Text(
                  'PEMERINTAH DAERAH PROVINSI JAWA BARAT',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'DINAS PENDIDIKAN',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Jalan. Dr. Radjiman No. 6 Telp. (022) 4264813 Fax. (022) 4264881',
                  style: pw.TextStyle(font: fontReg, fontSize: 8.5),
                ),
                pw.Text(
                  'Website : disdik.jabarprov.go.id',
                  style: pw.TextStyle(font: fontReg, fontSize: 8.5),
                ),
                pw.Text(
                  'e-mail: disdik@jabarprov.go.id/sekretariatdisdikjabar@gmail.com',
                  style: pw.TextStyle(font: fontReg, fontSize: 8.5),
                ),
                pw.Text(
                  'BANDUNG - 40171',
                  style: pw.TextStyle(font: fontReg, fontSize: 8.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TABEL BIODATA PEGAWAI (1 - 9) SESUAI TEMPLATE
  static pw.Widget buildBiodataTable(
    GuruModel guru, {
    required String unitKerja,
    bool isPage1 = false,
    bool compact = false,
  }) {
    final tmtGolClean = formatTanggalBersih(guru.tmtGolongan);
    final tmtJabClean = formatTanggalBersih(guru.jabatanTmt);
    final ttlClean = formatTanggalBersih(guru.tempatTglLahir);
    final namaPangkat = getNamaPangkat(guru.golongan);
    final pangkatLengkap = namaPangkat.isNotEmpty
        ? '$namaPangkat/${guru.golongan}/$tmtGolClean'
        : '${guru.golongan}/$tmtGolClean';

    final rows = [
      ['1', 'NAMA', guru.namaLengkap],
      ['2', 'NIP', guru.nip],
      ['3', 'NOMOR SERI KARPEG', guru.noKarpeg],
      ['4', 'TEMPAT/TGL. LAHIR', ttlClean],
      ['5', 'JENIS KELAMIN', guru.jenisKelamin.toUpperCase()],
      ['6', 'PANGKAT/GOLONGAN RUANG/TMT', pangkatLengkap],
      ['7', 'JABATAN/TMT', '${guru.jenjang.toUpperCase()}/$tmtJabClean'],
      ['8', 'UNIT KERJA', unitKerja],
      ['9', 'INSTANSI', 'PEMERINTAH PROVINSI JAWA BARAT'],
    ];

    return pw.Column(
      children: [
        // Baris Header Ter-merge
        if (isPage1)
          pw.Table(
            border: pw.TableBorder.all(width: 0.7),
            columnWidths: {0: const pw.FlexColumnWidth(10.0)},
            children: [
              pw.TableRow(
                children: [
                  cellLeft(
                    'PEJABAT FUNGSIONAL YANG DINILAI',
                    bold: true,
                    compact: compact,
                  ),
                ],
              ),
            ],
          )
        else
          pw.Table(
            border: pw.TableBorder.all(width: 0.7),
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(10.0),
            },
            children: [
              pw.TableRow(
                children: [
                  cellCenter('I', bold: true, compact: compact),
                  cellLeft(
                    'KETERANGAN PERORANGAN',
                    bold: true,
                    compact: compact,
                  ),
                ],
              ),
            ],
          ),
        // Isi Baris 1 - 9
        pw.Table(
          border: const pw.TableBorder(
            left: pw.BorderSide(width: 0.7),
            right: pw.BorderSide(width: 0.7),
            bottom: pw.BorderSide(width: 0.7),
            verticalInside: pw.BorderSide(width: 0.7),
            horizontalInside: pw.BorderSide(width: 0.7),
          ),
          columnWidths: {
            0: const pw.FixedColumnWidth(24),
            1: const pw.FlexColumnWidth(4.2),
            2: const pw.FixedColumnWidth(12),
            3: const pw.FlexColumnWidth(5.8),
          },
          children: rows
              .map(
                (r) => pw.TableRow(
                  children: [
                    cellCenter(r[0], compact: compact),
                    cellLeft(r[1], compact: compact),
                    cellCenter(':', compact: compact),
                    cellLeft(r[2], compact: compact),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // FOOTER TEMBUSAN & TANDA TANGAN SESUAI TEMPLATE
  static pw.Widget buildBoxedFooterTtd({
    required PdfAssetsBundle assets,
    required String namaGuru,
    required String tanggalPak,
    required bool isTte,
    required int pageNumber, // 1 = Konversi, 2 = Akumulasi, 3 = Penetapan
    bool compact = false,
  }) {
    final arialReg = assets.arialRegular ?? pw.Font.helvetica();
    final arialBold = assets.arialBold ?? pw.Font.helveticaBold();
    final double fontSize = compact ? 7.8 : 8.3;

    List<pw.Widget> tembusanWidgets;
    if (pageNumber == 1) {
      tembusanWidgets = [
        pw.Text(
          'ASLI Penetapan Angka Kredit untuk:',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          namaGuru,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Tembusan disampaikan kepada:',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Pimpinan Instansi Pembina Jabatan Fungsional yang bersangkutan;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Kepala Badan Kepegawaian Negara/Kepala Kantor Regional III BKN;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Sekretaris Daerah Provinsi Jawa Barat;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Kepala Dinas Pendidikan Provinsi Jawa Barat;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text('Yth. $namaGuru.', style: pw.TextStyle(fontSize: fontSize)),
      ];
    } else {
      tembusanWidgets = [
        pw.Text(
          'ASLI Penetapan Angka Kredit untuk:',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          namaGuru,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: compact ? 4 : 6),
        pw.Text(
          'Tembusan disampaikan kepada:',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Pimpinan Instansi Pembina Jabatan Fungsional yang bersangkutan;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Kepala Badan Kepegawaian Negara/Kepala Kantor Regional III BKN;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Sekretaris Daerah Provinsi Jawa Barat;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Kepala Dinas Pendidikan;',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Yth. Sekretariat Tim Penilai Kinerja PNS Pemerintah Provinsi Jawa Barat.',
          style: pw.TextStyle(fontSize: fontSize),
        ),
      ];
    }
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Expanded(
          flex: 6,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: tembusanWidgets,
          ),
        ),
        pw.SizedBox(width: 24),
        pw.Expanded(
          flex: 4,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Ditetapkan di Bandung',
                style: pw.TextStyle(fontSize: fontSize),
              ),
              pw.Text(
                'Pada tanggal $tanggalPak',
                style: pw.TextStyle(fontSize: fontSize),
              ),
              pw.SizedBox(height: 4),
              if (pageNumber == 1)
                pw.Text(
                  'Pejabat Penilai Kinerja.',
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              pw.Text(
                'KEPALA SEKOLAH SMAN 1 LEMBANG',
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'KABUPATEN BANDUNG BARAT,',
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              if (isTte)
                pw.Container(
                  width: compact ? 185 : 205, // Sesuaikan lebar agar proporsional seperti gambar 2
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black, width: 0.8),
                    borderRadius: pw.BorderRadius.circular(
                      10,
                    ), // Sudut melengkung seperti gambar 2
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      if (assets.logoTteKcd != null)
                        pw.Image(assets.logoTteKcd!, width: 32, height: 36)
                      else
                        pw.Container(width: 32, height: 36),
                      pw.SizedBox(width: 6),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Ditandatangani secara elektronik oleh :',
                              style: pw.TextStyle(
                                font: arialReg,
                                fontSize: compact ? 5.8 : 6.2,
                              ),
                            ),
                            pw.SizedBox(height: 1),
                            pw.Text(
                              'KEPALA SMA NEGERI 1 LEMBANG',
                              style: pw.TextStyle(
                                font: arialBold,
                                fontSize: compact ? 6.2 : 6.6,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: compact ? 10 : 12),
                            pw.Text(
                              'ANI KAROLINA, S.Pd., M.Pd.',
                              style: pw.TextStyle(
                                font: arialReg,
                                fontSize: compact ? 6.5 : 7.0,
                              ),
                            ),
                            pw.Text(
                              'Penata Tk.I, III/d',
                              style: pw.TextStyle(
                                font: arialReg,
                                fontSize: compact ? 6.0 : 6.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(height: compact ? 28 : 36),
                    pw.Text(
                      'ANI KAROLINA, S.Pd., M.Pd.',
                      style: pw.TextStyle(fontSize: fontSize),
                    ),
                    pw.Text(
                      'NIP. 197906062008012016',
                      style: pw.TextStyle(fontSize: fontSize),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget cellCenter(
    String text, {
    bool bold = false,
    bool compact = false,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(
        horizontal: 4,
        vertical: compact ? 2.2 : 3.2,
      ),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: compact ? 7.6 : 8.3,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget cellLeft(
    String text, {
    bool bold = false,
    bool compact = false,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(
        horizontal: 5,
        vertical: compact ? 2.2 : 3.2,
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: compact ? 7.6 : 8.3,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
