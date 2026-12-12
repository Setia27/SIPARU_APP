import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../models/arsip_pak_model.dart';
import '../../../models/guru_model.dart';
import '../../../models/riwayat_kinerja_model.dart';
import '../../../services/pdf_generator_service.dart';

class KartuArsipPakGuru extends StatefulWidget {
  final GuruModel guru;
  final List<ArsipPakModel> daftarArsipPak;
  final List<RiwayatKinerjaModel> riwayatPribadi;
  final bool isLoading;

  const KartuArsipPakGuru({
    super.key,
    required this.guru,
    required this.daftarArsipPak,
    required this.riwayatPribadi,
    required this.isLoading,
  });

  @override
  State<KartuArsipPakGuru> createState() => _KartuArsipPakGuruState();
}

class _KartuArsipPakGuruState extends State<KartuArsipPakGuru> {
  bool _isGeneratingDraft = false;

  Future<void> _bukaLinkPakResmi(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan dokumen PAK belum valid. Hubungi Admin kepegawaian.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _unduhDrafPakSementara() async {
    setState(() => _isGeneratingDraft = true);
    final pdfBytes = await PdfGeneratorService.generatePakPdf(
      guru: widget.guru,
      isTte: false,
      riwayatKinerja: widget.riwayatPribadi,
      minPangkat: widget.guru.targetAk,
    );
    await PdfGeneratorService.downloadOrPrintPdf(
      pdfBytes,
      'DRAF_PAK_${widget.guru.nip}.pdf',
    );
    if (mounted) setState(() => _isGeneratingDraft = false);
  }

  @override
  Widget build(BuildContext context) {
    final adaPakTerakhir = widget.guru.linkPdfTerakhir.trim().isNotEmpty;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Arsip Dokumen Penetapan Angka Kredit (PAK) Resmi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih dan unduh dokumen PAK resmi yang telah ditandatangani Kepala Sekolah sesuai tahun penetapannya:',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 14),
            if (widget.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (widget.daftarArsipPak.isNotEmpty)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.daftarArsipPak.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final arsip = widget.daftarArsipPak[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified,
                          color: Colors.green.shade700,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PAK Tahun ${arsip.tahunLabel}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                arsip.namaFile,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => _bukaLinkPakResmi(arsip.linkPdf),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Unduh'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            else if (adaPakTerakhir)
              ElevatedButton.icon(
                onPressed: () => _bukaLinkPakResmi(widget.guru.linkPdfTerakhir),
                icon: const Icon(Icons.download_for_offline),
                label: const Text('Unduh Dokumen PAK Terakhir'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: const Text(
                  'Belum ada dokumen PAK bertanda tangan resmi yang diunggah oleh Admin. Anda tetap dapat mengunduh pratinjau draf sementara di bawah ini:',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isGeneratingDraft ? null : _unduhDrafPakSementara,
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(
                  _isGeneratingDraft
                      ? 'Menyiapkan Draf...'
                      : 'Unduh Pratinjau Draf PAK',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
