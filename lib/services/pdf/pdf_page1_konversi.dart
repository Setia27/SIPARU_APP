import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/guru_model.dart';
import '../../models/riwayat_kinerja_model.dart';
import 'pdf_assets_helper.dart';

class PdfPage1Konversi {
  static pw.Page build({
    required PdfAssetsBundle assets,
    required GuruModel guru,
    required RiwayatKinerjaModel? riwayatTerakhir,
    required String nomorSurat1,
    required String masaPenilaian,
    required String tanggalPak,
    required String unitKerja,
    required bool isTte,
  }) {
    final String predikat = riwayatTerakhir?.predikat ?? 'Baik';
    final String persentase = riwayatTerakhir?.persentase ?? '100%';
    final double koefisien = riwayatTerakhir?.koefisien ?? 12.5;
    final double akDidapat = riwayatTerakhir?.akDidapat ?? 0.0;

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
                  'KONVERSI PREDIKAT KINERJA KE ANGKA KREDIT',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'NOMOR: $nomorSurat1',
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
                'Instansi: Pemerintah Provinsi Jawa Barat',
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
            isPage1: true,
          ),
          pw.SizedBox(height: 8),

          // Header Tabel Konversi (Ter-merge persis seperti template)
          pw.Table(
            border: pw.TableBorder.all(width: 0.7),
            columnWidths: {0: const pw.FlexColumnWidth(10.0)},
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellLeft(
                    'KONVERSI PREDIKAT KINERJA KE ANGKA KREDIT',
                    bold: true,
                  ),
                ],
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
              0: const pw.FlexColumnWidth(4.4),
              1: const pw.FlexColumnWidth(2.6),
              2: const pw.FlexColumnWidth(3.0),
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
                          'Hasil Penilaian Kinerja',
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
                          0: const pw.FlexColumnWidth(2.6),
                          1: const pw.FlexColumnWidth(1.8),
                        },
                        children: [
                          pw.TableRow(
                            children: [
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
                      'Koefisien per tahun',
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
                      vertical: 10,
                    ),
                    child: pw.Text(
                      'Angka Kredit yang didapat\n(Kolom 2 x kolom 3)',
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
          // Isi Tabel Konversi
          pw.Table(
            border: const pw.TableBorder(
              left: pw.BorderSide(width: 0.7),
              right: pw.BorderSide(width: 0.7),
              bottom: pw.BorderSide(width: 0.7),
              verticalInside: pw.BorderSide(width: 0.7),
              horizontalInside: pw.BorderSide(width: 0.7),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.6),
              1: const pw.FlexColumnWidth(1.8),
              2: const pw.FlexColumnWidth(2.6),
              3: const pw.FlexColumnWidth(3.0),
            },
            children: [
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter('1', bold: true),
                  PdfAssetsHelper.cellCenter('2', bold: true),
                  PdfAssetsHelper.cellCenter('3', bold: true),
                  PdfAssetsHelper.cellCenter('4', bold: true),
                ],
              ),
              pw.TableRow(
                children: [
                  PdfAssetsHelper.cellCenter(
                    PdfAssetsHelper.formatTitleCase(predikat),
                  ),
                  PdfAssetsHelper.cellCenter(persentase),
                  PdfAssetsHelper.cellCenter(koefisien.toStringAsFixed(3)),
                  PdfAssetsHelper.cellCenter(
                    akDidapat.toStringAsFixed(3),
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
            pageNumber: 1,
          ),
        ],
      ),
    );
  }
}
