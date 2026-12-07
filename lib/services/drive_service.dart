import 'dart:convert';
import 'dart:typed_data';
import 'database_service.dart';

class DriveService {
  static Future<String> uploadPdfToSiparu({
    required Uint8List pdfBytes,
    required String fileName,
    String? nip,
    bool isResmiTtd = false,
    String namaLengkap = '',
    String tahunLabel = '',
  }) async {
    final String base64Pdf = base64Encode(pdfBytes);

    final response = await DatabaseService.postAction({
      'action': 'upload_pdf',
      'fileName': fileName,
      'fileBase64': base64Pdf,
      'nip': nip ?? '',
      'isResmiTtd': isResmiTtd,
      'namaLengkap': namaLengkap,
      'tahunLabel': tahunLabel,
    });

    if (response['status'] == 'success') {
      return response['fileUrl'] ?? '';
    }
    throw Exception(response['message'] ?? 'Gagal mengunggah PDF ke Google Drive');
  }
}
