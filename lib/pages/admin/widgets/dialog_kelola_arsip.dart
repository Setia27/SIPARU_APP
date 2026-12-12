import 'package:flutter/material.dart';
import '../../../models/arsip_pak_model.dart';
import '../../../models/guru_model.dart';
import '../../../services/database_service.dart';

class DialogKelolaArsip extends StatefulWidget {
  final GuruModel guru;
  final List<ArsipPakModel> arsipGuru;
  final VoidCallback onArsipChanged;

  const DialogKelolaArsip({
    super.key,
    required this.guru,
    required this.arsipGuru,
    required this.onArsipChanged,
  });

  static Future<void> show(
    BuildContext context, {
    required GuruModel guru,
    required List<ArsipPakModel> arsipGuru,
    required VoidCallback onArsipChanged,
  }) {
    return showDialog(
      context: context,
      builder: (_) => DialogKelolaArsip(
        guru: guru,
        arsipGuru: List.from(arsipGuru),
        onArsipChanged: onArsipChanged,
      ),
    );
  }

  @override
  State<DialogKelolaArsip> createState() => _DialogKelolaArsipState();
}

class _DialogKelolaArsipState extends State<DialogKelolaArsip> {
  late List<ArsipPakModel> _listArsip;

  @override
  void initState() {
    super.initState();
    _listArsip = widget.arsipGuru
      ..sort((a, b) => a.tahunLabel.compareTo(b.tahunLabel));
  }

  Future<void> _hapusBerkas(int index) async {
    final item = _listArsip[index];
    final yakin = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus Berkas PAK?'),
        content: Text(
          'Yakin ingin menghapus berkas "${item.tahunLabel}"? Setelah dihapus, periode ini dapat diunggah ulang.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    final res = await DatabaseService.hapusArsipPdf(
      nip: widget.guru.nip,
      tahunLabel: item.tahunLabel,
    );

    if (!mounted) return;
    if (res['status'] == 'success') {
      setState(() => _listArsip.removeAt(index));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Berkas dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onArsipChanged();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menghapus'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Kelola Berkas PAK Resmi - ${widget.guru.namaLengkap}'),
      content: SizedBox(
        width: 460,
        child: _listArsip.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Belum ada berkas PAK bertanda tangan yang diunggah untuk guru ini.',
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                itemCount: _listArsip.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, index) {
                  final item = _listArsip[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.picture_as_pdf,
                      color: Colors.red,
                    ),
                    title: Text(
                      item.tahunLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      item.namaFile,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_forever, color: Colors.red),
                      tooltip: 'Hapus Berkas Ini',
                      onPressed: () => _hapusBerkas(index),
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}
