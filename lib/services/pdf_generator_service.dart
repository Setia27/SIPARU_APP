import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/guru_model.dart';
import '../models/riwayat_kinerja_model.dart';
import 'pdf/pdf_assets_helper.dart';
import 'pdf/pdf_page1_konversi.dart';
import 'pdf/pdf_page2_akumulasi.dart';
import 'pdf/pdf_page3_penetapan.dart';

class PdfGeneratorService {
  static Future<Uint8List> generatePakPdf({
    required GuruModel guru,
    required bool isTte,
    List<RiwayatKinerjaModel> riwayatKinerja = const [],
    DateTime? tanggalSurat,
    String nomorUrutSurat = '001',
    String unitKerja = 'SMAN 1 LEMBANG KABUPATEN BANDUNG BARAT SATUAN PENDIDIKAN KABUPATEN BANDUNG BARAT CABANG PENDIDIKAN WILAYAH VI DINAS PENDIDIKAN',
    double? minPangkat,
    double? minJenjang,
  }) async {
    // 1. Muat aset dari cache memori (instan setelah cetak pertama)
    final assets = await PdfAssetsHelper.loadAssets();

    // 2. Pasang Bookman Old Style sebagai font utama isi surat
    final pdf = pw.Document(
      theme: (assets.bookmanRegular != null && assets.bookmanBold != null)
          ? pw.ThemeData.withFont(
              base: assets.bookmanRegular!,
              bold: assets.bookmanBold!,
            )
          : pw.ThemeData.withFont(
              base: pw.Font.times(),
              bold: pw.Font.timesBold(),
            ),
    );

    // 3. Susun nomor surat 3 halaman berurutan dengan bulan Romawi
    final DateTime tglPak = tanggalSurat ?? DateTime.now();
    final String tanggalPakStr = PdfAssetsHelper.formatTanggalIndonesia(tglPak);
    const romawiList = [
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
      'XII',
    ];
    final String bulanRomawi = romawiList[tglPak.month - 1];

    final rawInput = nomorUrutSurat.trim().isEmpty
        ? '001'
        : nomorUrutSurat.trim();
    final angkaAwal = int.tryParse(rawInput) ?? 1;
    final panjangDigit = rawInput.length < 3 ? 3 : rawInput.length;

    final u1 = angkaAwal.toString().padLeft(panjangDigit, '0');
    final u2 = (angkaAwal + 1).toString().padLeft(panjangDigit, '0');
    final u3 = (angkaAwal + 2).toString().padLeft(panjangDigit, '0');
    final suffix =
        '/KPG.03.03/SMAN1LBG-CADISDIKWIL.VI/$bulanRomawi/${tglPak.year}';

    final nomorSurat1 = '$u1$suffix';
    final nomorSurat2 = '$u2$suffix';
    final nomorSurat3 = '$u3$suffix';

    // 4. Hitung rincian riwayat kinerja & distribusi AK Pendidikan berdasarkan tahun
    final List<RiwayatKinerjaModel> sortedRiwayat = List.from(riwayatKinerja)
      ..sort((a, b) => a.tahun.compareTo(b.tahun));

    final RiwayatKinerjaModel? riwayatTerakhir = sortedRiwayat.isNotEmpty
        ? sortedRiwayat.last
        : null;

    final int tahunPenetapan = riwayatTerakhir != null
        ? riwayatTerakhir.tahun
        : (tglPak.year - 1);

    final String masaPenilaian = riwayatTerakhir != null
        ? PdfAssetsHelper.formatPeriodeTanggalPdf(
            riwayatTerakhir.periodik,
            riwayatTerakhir.tahun,
          )
        : '01-01-$tahunPenetapan s.d 31-12-$tahunPenetapan';

    final double akIntegrasi = guru.akIntegrasi;
    double akLama = 0.0;
    double akBaru = 0.0;

    if (sortedRiwayat.isNotEmpty) {
      akBaru = sortedRiwayat.last.akDidapat;
      for (int i = 0; i < sortedRiwayat.length - 1; i++) {
        akLama += sortedRiwayat[i].akDidapat;
      }
    } else {
      akBaru = guru.totalAk;
    }

    // Logika tahun perolehan AK Pendidikan:
    // - Jika tahunPenetapan < tahunPendidikan  -> belum didapat (0)
    // - Jika tahunPenetapan == tahunPendidikan -> masuk Baris 5 (akPendidikanBaru)
    // - Jika tahunPenetapan > tahunPendidikan  -> melebur ke akLama (Baris 5 jadi 0)
    final int? tahunPendidikanInt = int.tryParse(guru.tahunAkPendidikan.trim());
    double akPendidikanBaru = 0.0;

    if (guru.akPendidikan > 0) {
      if (tahunPendidikanInt == null || tahunPenetapan == tahunPendidikanInt) {
        akPendidikanBaru = guru.akPendidikan;
      } else if (tahunPenetapan > tahunPendidikanInt) {
        akLama += guru.akPendidikan; // Melebur ke saldo AK Lama di Baris 4
      }
    }

    final double totalKonversi = akLama + akBaru;

    // 5. Rakit Halaman 1, 2, dan 3 dari masing-masing modul
    pdf.addPage(
      PdfPage1Konversi.build(
        assets: assets,
        guru: guru,
        riwayatTerakhir: riwayatTerakhir,
        nomorSurat1: nomorSurat1,
        masaPenilaian: masaPenilaian,
        tanggalPak: tanggalPakStr,
        unitKerja: unitKerja,
        isTte: isTte,
      ),
    );

    pdf.addPage(
      PdfPage2Akumulasi.build(
        assets: assets,
        guru: guru,
        barisRiwayat: sortedRiwayat,
        akIntegrasi: akIntegrasi,
        totalKonversi: totalKonversi,
        nomorSurat2: nomorSurat2,
        masaPenilaian: masaPenilaian,
        tanggalPak: tanggalPakStr,
        unitKerja: unitKerja,
        isTte: isTte,
      ),
    );

    pdf.addPage(
      PdfPage3Penetapan.build(
        assets: assets,
        guru: guru,
        akIntegrasi: 0.0, // <-- Ubah dari akIntegrasi menjadi 0.0
        akLama:
            akLama +
            akIntegrasi, // <-- Ubah dari akLama menjadi akLama + akIntegrasi
        akBaru: akBaru,
        totalKonversi: totalKonversi + akIntegrasi, // <-- Ubah dari totalKonversi menjadi totalKonversi + akIntegrasi
        akPendidikan: akPendidikanBaru,
        nomorSurat3: nomorSurat3,
        masaPenilaian: masaPenilaian,
        tanggalPak: tanggalPakStr,
        unitKerja: unitKerja,
        isTte: isTte,
      ),
    );

    return pdf.save();
  }

  static Future<void> downloadOrPrintPdf(
    Uint8List pdfBytes,
    String fileName,
  ) async {
    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
      name: fileName,
    );
  }
}
