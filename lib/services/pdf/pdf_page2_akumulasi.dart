import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import 'pdf_assets_helper.dart';

class PdfPage2Akumulasi {
  static pw.Page build({
    required PdfAssetsBundle assets,
    required GuruModel guru,
    required List<RiwayatKinerjaModel> barisRiwayat,
    required double akIntegrasi,
    required double totalKonversi,
    required String nomorSurat2,
    required String masaPenilaian,
    required String tanggalPak,
    required String unitKerja,
    required bool isTte,
  }) {
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          PdfAssetsHelper.buildKopSurat(assets),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'AKUMULASI ANGKA KREDIT',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'NOMOR: $nomorSurat2',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Instansi : Pemerintah Provinsi Jawa Barat',
                style: const pw.TextStyle(fontSize: 8.3),
              ),
              pw.Text(
                'Periode: $masaPenilaian',
                style: const pw.TextStyle(fontSize: 8.3),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          PdfAssetsHelper.buildBiodataTable(
            guru,
            unitKerja: unitKerja,
            isPage1: false,
          ),
          pw.SizedBox(height: 8),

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
                  ),
                ],
              ),
            ],
          ),
          // Header Tabel Akumulasi Ter-merge
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(6.4),
              1: const pw.FlexColumnWidth(1.6),
              2: const pw.FlexColumnWidth(2.0),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Column(
                    children: [
                      pw.Container(
                        width: double.infinity,
                        padding: const pw.EdgeInsets.symmetric(vertical: 4),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(bottom: pw.BorderSide(width: 0.7)),
                        ),
                        child: pw.Text(
                          'HASIL PENILAIAN KINERJA',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 8.3,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Table(
                        border: const pw.TableBorder(
                          verticalInside: pw.BorderSide(width: 0.7),
                        ),
                        columnWidths: {
                          0: const pw.FlexColumnWidth(1.1),
                          1: const pw.FlexColumnWidth(2.1),
                          2: const pw.FlexColumnWidth(1.7),
                          3: const pw.FlexColumnWidth(1.5),
                        },
                        children: [
                          pw.TableRow(
                            children: [
                              PdfAssetsHelper.cellCenter('TAHUN', bold: true),
                              PdfAssetsHelper.cellCenter(
                                'PERIODIK (BULAN)',
                                bold: true,
                              ),
                              PdfAssetsHelper.cellCenter(
                                'PREDIKAT',
                                bold: true,
                              ),
                              PdfAssetsHelper.cellCenter(
                                'PROSENTASE',
                                bold: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: pw.Text(
                      'KOEFISIEN PER TAHUN',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 8.3,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: pw.Text(
                      'ANGKA KREDIT YANG DIDAPAT',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 8.3,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Isi Tabel Akumulasi
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
              horizontalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.1),
              1: const pw.FlexColumnWidth(2.1),
              2: const pw.FlexColumnWidth(1.7),
              3: const pw.FlexColumnWidth(1.5),
              4: const pw.FlexColumnWidth(1.6),
              5: const pw.FlexColumnWidth(2.0),
            },
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter('1', bold: true),
                  PdfAssetsHelper.cellCenter('2', bold: true),
                  PdfAssetsHelper.cellCenter('3', bold: true),
                  PdfAssetsHelper.cellCenter('4', bold: true),
                  PdfAssetsHelper.cellCenter('5', bold: true),
                  PdfAssetsHelper.cellCenter('6', bold: true),
                ],
              ),
              if (akIntegrasi > 0)
                pw.TableRow(
                  children: [
                    PdfAssetsHelper.cellCenter('2022'),
                    PdfAssetsHelper.cellCenter('s.d Desember'),
                    PdfAssetsHelper.cellCenter('-'),
                    PdfAssetsHelper.cellCenter('-'),
                    PdfAssetsHelper.cellCenter('-'),
                    PdfAssetsHelper.cellCenter(akIntegrasi.toStringAsFixed(3)),
                  ],
                ),
              ...barisRiwayat.map(
                (r) => pw.TableRow(
                  children: [
                    PdfAssetsHelper.cellCenter('${r.tahun}'),
                    PdfAssetsHelper.cellCenter(
                      PdfAssetsHelper.formatPeriodikPdf(r.periodik),
                    ),
                    PdfAssetsHelper.cellCenter(
                      PdfAssetsHelper.formatTitleCase(r.predikat),
                    ),
                    PdfAssetsHelper.cellCenter(r.persentase),
                    PdfAssetsHelper.cellCenter(r.koefisien.toStringAsFixed(3)),
                    PdfAssetsHelper.cellCenter(r.akDidapat.toStringAsFixed(3)),
                  ],
                ),
              ),
            ],
          ),
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(8.0),
              1: const pw.FlexColumnWidth(2.0),
            },
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellLeft(
                    'JUMLAH ANGKA KREDIT YANG DIPEROLEH',
                    bold: true,
                  ),
                  PdfAssetsHelper.cellCenter(
                    (akIntegrasi + totalKonversi).toStringAsFixed(3),
                    bold: true,
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          PdfAssetsHelper.buildBoxedFooterTtd(
            assets: assets,
            namaGuru: guru.namaLengkap,
            tanggalPak: tanggalPak,
            isTte: isTte,
            pageNumber: 2,
          ),
        ],
      ),
    );
  }
}
