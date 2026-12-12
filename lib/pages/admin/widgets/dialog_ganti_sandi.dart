import 'package:flutter/material.dart';
import '../../../services/database_service.dart';

class DialogGantiSandi extends StatefulWidget {
  final String nip;
  const DialogGantiSandi({super.key, required this.nip});

  static Future<void> show(BuildContext context, String nip) {
    return showDialog(
      context: context,
      builder: (_) => DialogGantiSandi(nip: nip),
    );
  }

  @override
  State<DialogGantiSandi> createState() => _DialogGantiSandiState();
}

class _DialogGantiSandiState extends State<DialogGantiSandi> {
  final _lamaCtrl = TextEditingController();
  final _baruCtrl = TextEditingController();
  final _konfirmasiCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _lamaCtrl.dispose();
    _baruCtrl.dispose();
    _konfirmasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpanSandi() async {
    if (_baruCtrl.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi baru minimal 6 karakter!')),
      );
      return;
    }
    if (_baruCtrl.text.trim() != _konfirmasiCtrl.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi kata sandi baru tidak cocok!')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await DatabaseService.gantiPassword(
      nip: widget.nip,
      passwordLama: _lamaCtrl.text.trim(),
      passwordBaru: _baruCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['status'] == 'success') {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal mengubah kata sandi'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ganti Kata Sandi Akun'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _lamaCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Lama',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baruCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Baru (min. 6 karakter)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _konfirmasiCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Ulangi Kata Sandi Baru',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _simpanSandi,
          child: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan Sandi'),
        ),
      ],
    );
  }
}