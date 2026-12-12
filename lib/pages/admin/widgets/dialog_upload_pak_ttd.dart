import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../models/arsip_pak_model.dart';
import '../../../models/guru_model.dart';
import '../../../models/riwayat_kinerja_model.dart';
import '../../../services/drive_service.dart';

class DialogUploadPakTtd {
  static Future<void> show(
    BuildContext context, {
    required GuruModel guru,
    required List<RiwayatKinerjaModel> riwayatGuru,
    required List<ArsipPakModel> arsipGuru,
    required VoidCallback onSuccessUpload,
  }) async {
    // Bangun daftar periode dinamis dari PAK Integrasi + Riwayat Kinerja Guru
    final Set<String> setPeriode = {
      if (guru.akIntegrasi > 0) '2022 (PAK Integrasi)',
      ...riwayatGuru.map((r) => '${r.tahun} (${r.periodik})'),
      '2023 (Januari-Desember)',
      '2024 (Januari-Desember)',
      '2025 (Januari-Desember)',
      '2026 (Januari-Desember)',
      '2027 (Januari-Desember)',
    };
    final daftarPeriode = setPeriode.toList();

    String tahunTerpilih = daftarPeriode.firstWhere(
      (p) => !arsipGuru.any((a) => a.tahunLabel == p),
      orElse: () => daftarPeriode.first,
    );

    final String? konfirmasiTahun = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          final sudahAda = arsipGuru.any((a) => a.tahunLabel == tahunTerpilih);
          return AlertDialog(
            title: Text('Upload PAK Resmi - ${guru.namaLengkap}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Tahun / Periode Dokumen PAK yang akan diunggah:',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: tahunTerpilih,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tahun / Periode PAK',
                    border: OutlineInputBorder(),
                  ),
                  items: daftarPeriode.map((t) {
                    final terkunci = arsipGuru.any((a) => a.tahunLabel == t);
                    return DropdownMenuItem(
                      value: t,
                      child: Text(
                        terkunci ? '$t (Sudah Diupload ✓)' : t,
                        style: TextStyle(
                          color: terkunci ? Colors.grey : Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDlgState(() => tahunTerpilih = v);
                  },
                ),
                if (sudahAda) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Periode ini sudah pernah diupload. Hapus berkas lama lewat tombol "Hapus PDF" jika ingin menggantinya.',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton.icon(
                onPressed: sudahAda
                    ? null
                    : () => Navigator.pop(ctx, tahunTerpilih),
                icon: const Icon(Icons.folder_open),
                label: const Text('Pilih File PDF'),
              ),
            ],
          );
        },
      ),
    );

    if (konfirmasiTahun == null) return;

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (files.isEmpty) return;

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mengunggah PAK $konfirmasiTahun ke Google Drive...'),
      ),
    );

    final fileBytes = await files.first.readAsBytes();

    final labelBersih = konfirmasiTahun
        .replaceAll(' ', '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('/', '-');
    final fileName = 'PAK_RESMI_TTD${guru.nip}_$labelBersih.pdf';

    final urlDrive = await DriveService.uploadPdfToSiparu(
      pdfBytes: fileBytes,
      fileName: fileName,
      nip: guru.nip,
      isResmiTtd: true,
      namaLengkap: guru.namaLengkap,
      tahunLabel: konfirmasiTahun,
    );

    if (!context.mounted) return;
    if (urlDrive.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'PAK $konfirmasiTahun berhasil diunggah & tersedia di akun guru!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      onSuccessUpload();
    }
  }
}
