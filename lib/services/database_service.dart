import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/guru_model.dart';
import '../models/riwayat_kinerja_model.dart';
import '../models/arsip_pak_model.dart';

class SiparuAllData {
  final List<GuruModel> daftarGuru;
  final List<RiwayatKinerjaModel> daftarRiwayat;
  final List<ArsipPakModel> daftarArsip;

  SiparuAllData({
    required this.daftarGuru,
    required this.daftarRiwayat,
    required this.daftarArsip,
  });
}

class DatabaseService {
  // Ganti dengan URL Web App Google Apps Script Anda
  static const String scriptUrl =
      'https://script.google.com/macros/s/AKfycbwPLCTjxDg9kvfKekuRzbEEaEkpfAex4oCNvSXEgIFaEG4KiljpX6o-JiRLVdcgHRs6/exec';

  // OPTIMASI: Ambil Guru + Riwayat + Arsip dalam 1x panggilan jaringan (3x lebih cepat)
  static Future<SiparuAllData> fetchAllData() async {
    final response = await http.get(Uri.parse(scriptUrl));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        final List<dynamic> listGuru = decoded['data'] ?? [];
        final List<dynamic> listRiwayat = decoded['riwayat'] ?? [];
        final List<dynamic> listArsip = decoded['arsip'] ?? [];

        return SiparuAllData(
          daftarGuru: listGuru.map((j) => GuruModel.fromJson(j)).toList(),
          daftarRiwayat: listRiwayat
              .map((j) => RiwayatKinerjaModel.fromJson(j))
              .toList(),
          daftarArsip: listArsip.map((j) => ArsipPakModel.fromJson(j)).toList(),
        );
      }
    }
    throw Exception('Gagal mengambil data dari Google Sheets');
  }

  static Future<List<GuruModel>> getAllGuru() async {
    final all = await fetchAllData();
    return all.daftarGuru;
  }

  static Future<List<RiwayatKinerjaModel>> getAllRiwayatKinerja() async {
    final all = await fetchAllData();
    return all.daftarRiwayat;
  }

  static Future<List<ArsipPakModel>> getAllArsipPak() async {
    final all = await fetchAllData();
    return all.daftarArsip;
  }

  static Future<Map<String, dynamic>> postAction(
    Map<String, dynamic> payload,
  ) async {
    final response = await http.post(
      Uri.parse(scriptUrl),
      headers: {'Content-Type': 'text/plain;charset=utf-8'},
      body: jsonEncode(payload),
    );
    if (response.statusCode == 200 || response.statusCode == 302) {
      if (response.body.isNotEmpty) {
        return jsonDecode(response.body);
      }
      return {'status': 'success', 'message': 'Berhasil diproses'};
    }
    throw Exception('Gagal terhubung ke server Apps Script');
  }

  static Future<Map<String, dynamic>> tambahGuru(GuruModel guru) {
    return postAction({'action': 'tambah_guru', 'data': guru.toJson()});
  }

  static Future<Map<String, dynamic>> updateAngkaKredit({
    required String nip,
    required String namaLengkap,
    required int tahun,
    required String bulan,
    required String predikat,
    required String persentase,
    required double koefisien,
    required double tambahanAk,
  }) {
    return postAction({
      'action': 'update_ak',
      'nip': nip,
      'namaLengkap': namaLengkap,
      'tahun': tahun,
      'bulan': bulan,
      'predikat': predikat,
      'persentase': persentase,
      'koefisien': koefisien,
      'tambahanAk': tambahanAk,
    });
  }

  static Future<Map<String, dynamic>> updateAkPendidikan({
    required String nip,
    required double akPendidikan,
    required String tahunAkPendidikan,
  }) {
    return postAction({
      'action': 'update_pendidikan',
      'nip': nip,
      'akPendidikan': akPendidikan,
      'tahun_ak_pendidikan': tahunAkPendidikan,
    });
  }

  static Future<Map<String, dynamic>> updateKenaikanPangkat({
    required String nip,
    required String golonganBaru,
    required String jenjangBaru,
    required String tmtBaru,
    required double targetAkBaru,
    required bool resetAk,
  }) {
    return postAction({
      'action': 'update_pangkat',
      'nip': nip,
      'golonganBaru': golonganBaru,
      'jenjangBaru': jenjangBaru,
      'tmtBaru': tmtBaru,
      'targetAkBaru': targetAkBaru,
      'resetAk': resetAk,
    });
  }

  // BARU: Hapus Berkas Arsip PAK yang Salah Upload
  static Future<Map<String, dynamic>> hapusArsipPdf({
    required String nip,
    required String tahunLabel,
  }) {
    return postAction({
      'action': 'hapus_arsip',
      'nip': nip,
      'tahunLabel': tahunLabel,
    });
  }

  // BARU: Ganti Password Guru
  static Future<Map<String, dynamic>> gantiPassword({
    required String nip,
    required String passwordLama,
    required String passwordBaru,
  }) {
    return postAction({
      'action': 'ganti_password',
      'nip': nip,
      'passwordLama': passwordLama,
      'passwordBaru': passwordBaru,
    });
  }
}