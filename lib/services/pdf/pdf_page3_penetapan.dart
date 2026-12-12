import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/guru_model.dart';
import 'pdf_assets_helper.dart';

class PdfPage3Penetapan {
  static double _getTargetPangkatMurni(String gol) {
    if (gol == 'III/a' || gol == 'III/b') return 50.0;
    if (gol == 'III/c' || gol == 'III/d') return 100.0;
    return 150.0;
  }

  static double _getTargetJenjangMurni(String gol) {
    if (gol == 'III/a' || gol == 'III/b') return 100.0;
    if (gol == 'III/c' || gol == 'III/d') return 200.0;
    return 450.0;
  }

  static String _getTargetKenaikan(String gol) {
    switch (gol) {
      case 'III/a':
        return 'GURU AHLI PERTAMA PANGKAT/GOLONGAN RUANG PENATA MUDA TK. I (III/b)';
      case 'III/b':
        return 'GURU AHLI MUDA PANGKAT/GOLONGAN RUANG PENATA (III/c)';
      case 'III/c':
        return 'GURU AHLI MUDA PANGKAT/GOLONGAN RUANG PENATA TK. I (III/d)';
      case 'III/d':
        return 'GURU AHLI MADYA PANGKAT/GOLONGAN RUANG PEMBINA (IV/a)';
      case 'IV/a':
        return 'GURU AHLI MADYA PANGKAT/GOLONGAN RUANG PEMBINA TK. I (IV/b)';
      case 'IV/b':
        return 'GURU AHLI MADYA PANGKAT/GOLONGAN RUANG PEMBINA UTAMA MUDA (IV/c)';
      case 'IV/c':
        return 'GURU AHLI UTAMA PANGKAT/GOLONGAN RUANG PEMBINA UTAMA MADYA (IV/d)';
      default:
        return 'JENJANG/PANGKAT SETINGKAT LEBIH TINGGI';
    }
  }

  static pw.Page build({
    required PdfAssetsBundle assets,
    required GuruModel guru,
    required double akIntegrasi,
    required double akLama,
    required double akBaru,
    required double totalKonversi,
    required double akPendidikan,
    required String nomorSurat3,
    required String masaPenilaian,
    required String tanggalPak,
    required String unitKerja,
    required bool isTte,
  }) {
    final double totalKumulatif = akIntegrasi + totalKonversi + akPendidikan;
    final double tampilanMinPangkat = _getTargetPangkatMurni(guru.golongan);
    final double tampilanMinJenjang = _getTargetJenjangMurni(guru.golongan);

    final double pengurangPangkat = guru.pengurangPangkat;
    final double pengurangJenjang = tampilanMinJenjang;

    final double selisihPangkat = (pengurangPangkat - totalKumulatif).abs();
    final double selisihJenjang = (pengurangJenjang - totalKumulatif).abs();
    final bool cukupPangkat = totalKumulatif >= pengurangPangkat;

    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          PdfAssetsHelper.buildKopSurat(assets),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'PENETAPAN ANGKA KREDIT',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'NOMOR: $nomorSurat3',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Instansi: Pemerintah Provinsi Jawa Barat',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.Text(
                'Masa Penilaian: $masaPenilaian',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          PdfAssetsHelper.buildBiodataTable(
            guru,
            unitKerja: unitKerja,
            isPage1: false,
            compact: true,
          ),
          pw.SizedBox(height: 5),

          // Baris Judul Blok: HASIL PENILAIAN ANGKA KREDIT
          pw.Table(
            border: pw.TableBorder.all(width: 0.7),
            columnWidths: {0: const pw.FlexColumnWidth(10.0)},
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellLeft(
                    'HASIL PENILAIAN ANGKA KREDIT',
                    bold: true,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          // Tabel II: Penetapan Angka Kredit
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
              horizontalInside: pw.BorderSide(width: 0.7),
            ),
                        columnWidths: {
              0: const pw.FixedColumnWidth(22),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FixedColumnWidth(68),
              3: const pw.FixedColumnWidth(68),
              4: const pw.FixedColumnWidth(68),
              5: const pw.FixedColumnWidth(78),
            },

            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter('II', bold: true, compact: true),
                  PdfAssetsHelper.cellLeft(
                    'PENETAPAN ANGKA KREDIT',
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter('LAMA', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('BARU', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter(
                    'JUMLAH',
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    'KETERANGAN',
                    bold: true,
                    compact: true,
                  ),
                ],
              ),
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter('1', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('2', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('3', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('4', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('5', bold: true, compact: true),
                  PdfAssetsHelper.cellCenter('6', bold: true, compact: true),
                ],
              ),
              _buildDetailRow(
                '1',
                'AK DASAR YANG DIBERIKAN',
                '-',
                '-',
                '-',
                '-',
              ),
              _buildDetailRow('2', 'AK JF LAMA', '-', '-', '-', '-'),
              _buildDetailRow(
                '3',
                'AK PENYESUAIAN/ PENYETARAAN',
                akIntegrasi > 0 ? akIntegrasi.toStringAsFixed(3) : '-',
                '-',
                akIntegrasi > 0 ? akIntegrasi.toStringAsFixed(3) : '-',
                '-',
              ),
              _buildDetailRow(
                '4',
                'AK KONVERSI',
                akLama > 0 ? akLama.toStringAsFixed(3) : '-',
                akBaru > 0 ? akBaru.toStringAsFixed(3) : '-',
                totalKonversi > 0 ? totalKonversi.toStringAsFixed(3) : '-',
                '-',
              ),
              _buildDetailRow(
                '5',
                'AK YANG DIPEROLEH DARI PENINGKATAN PENDIDIKAN',
                '-',
                akPendidikan > 0 ? akPendidikan.toStringAsFixed(3) : '-',
                akPendidikan > 0 ? akPendidikan.toStringAsFixed(3) : '-',
                (akPendidikan > 0 && guru.tahunAkPendidikan.isNotEmpty)
                    ? 'Tahun ${guru.tahunAkPendidikan}'
                    : '-',
              ),
              _buildDetailRow(
                '6',
                'AK YANG DIPEROLEH DARI KENAIKAN PANGKAT LUAR BIASA',
                '-',
                '-',
                '-',
                '-',
              ),
            ],
          ),

          // Baris Jumlah Kumulatif
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
            ),
                        columnWidths: {
              0: const pw.FlexColumnWidth(1),
              1: const pw.FixedColumnWidth(68),
              2: const pw.FixedColumnWidth(68),
              3: const pw.FixedColumnWidth(68),
              4: const pw.FixedColumnWidth(78),
            },
 
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellLeft(
                    'JUMLAH ANGKA KREDIT KUMULATIF',
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    (akIntegrasi + akLama).toStringAsFixed(3),
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    (akBaru + akPendidikan).toStringAsFixed(3),
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    totalKumulatif.toStringAsFixed(3),
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter('-', compact: true),
                ],
              ),
            ],
          ),

          // Tabel Keterangan: Header & Baris Minimal Pangkat/Jenjang
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
              horizontalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(5.5),
              1: const pw.FlexColumnWidth(2.2),
              2: const pw.FlexColumnWidth(2.3),
            },
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter(
                    'KETERANGAN',
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    'PANGKAT',
                    bold: true,
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    'JENJANG JABATAN',
                    bold: true,
                    compact: true,
                  ),
                ],
              ),
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellLeft(
                    'ANGKA KREDIT MINIMAL YANG HARUS DIPENUHI UNTUK KENAIKAN PANGKAT/ JENJANG',
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    tampilanMinPangkat.toStringAsFixed(3),
                    compact: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    tampilanMinJenjang.toStringAsFixed(3),
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          // Tabel 2 Baris Terpisah untuk Keterangan PANGKAT & JENJANG JABATAN (Angka Ter-merge Vertikal Persis Template)
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(5.5),
              1: const pw.FlexColumnWidth(2.2),
              2: const pw.FlexColumnWidth(2.3),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2.5,
                        ),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(bottom: pw.BorderSide(width: 0.7)),
                        ),
                        child: pw.Text(
                          cukupPangkat
                              ? 'KELEBIHAN ANGKA KREDIT YANG HARUS DICAPAI UNTUK KENAIKAN PANGKAT'
                              : 'KEKURANGAN ANGKA KREDIT YANG HARUS DICAPAI UNTUK KENAIKAN PANGKAT',
                          style: const pw.TextStyle(fontSize: 7.5),
                        ),
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2.5,
                        ),
                        child: pw.Text(
                          totalKumulatif >= pengurangJenjang
                              ? 'KELEBIHAN ANGKA KREDIT YANG HARUS DICAPAI UNTUK KENAIKAN JENJANG'
                              : 'KEKURANGAN ANGKA KREDIT YANG HARUS DICAPAI UNTUK KENAIKAN JENJANG',
                          style: const pw.TextStyle(fontSize: 7.5),
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 10,
                    ),
                    child: pw.Text(
                      selisihPangkat.toStringAsFixed(3),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 7.6),
                    ),
                  ),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 10,
                    ),
                    child: pw.Text(
                      selisihJenjang.toStringAsFixed(3),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 7.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Kotak Pertimbangan Kenaikan Pangkat/Jenjang (Menyatu dengan Tabel)
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                left: pw.BorderSide(width: 0.7),
                right: pw.BorderSide(width: 0.7),
                bottom: pw.BorderSide(width: 0.7),
              ),
            ),
            child: pw.Text(
              cukupPangkat
                  ? 'DAPAT DIPERTIMBANGKAN UNTUK KENAIKAN PANGKAT SETINGKAT LEBIH TINGGI MENJADI ${_getTargetKenaikan(guru.golongan)}.'
                  : 'BELUM DAPAT DIPERTIMBANGKAN UNTUK KENAIKAN PANGKAT SETINGKAT LEBIH TINGGI MENJADI ${_getTargetKenaikan(guru.golongan)}.',
              style: pw.TextStyle(
                fontSize: 7.8,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 12),
          PdfAssetsHelper.buildBoxedFooterTtd(
            assets: assets,
            namaGuru: guru.namaLengkap,
            tanggalPak: tanggalPak,
            isTte: isTte,
            pageNumber: 3,
            compact: true,
          ),
        ],
      ),
    );
  }

  static pw.TableRow _buildDetailRow(
    String no,
    String uraian,
    String lama,
    String baru,
    String jumlah,
    String ket,
  ) {
    return pw.TableRow(
      children: [
        PdfAssetsHelper.cellCenter(no, compact: true),
        PdfAssetsHelper.cellLeft(uraian, compact: true),
        PdfAssetsHelper.cellCenter(lama, compact: true),
        PdfAssetsHelper.cellCenter(baru, compact: true),
        PdfAssetsHelper.cellCenter(jumlah, compact: true),
        PdfAssetsHelper.cellCenter(ket, compact: true),
      ],
    );
  }
}
