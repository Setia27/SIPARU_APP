class ArsipPakModel {
  final String nip;
  final String namaLengkap;
  final String tahunLabel;
  final String namaFile;
  final String linkPdf;

  ArsipPakModel({
    required this.nip,
    required this.namaLengkap,
    required this.tahunLabel,
    required this.namaFile,
    required this.linkPdf,
  });

  factory ArsipPakModel.fromJson(Map<String, dynamic> json) {
    return ArsipPakModel(
      nip: json['nip']?.toString() ?? '',
      namaLengkap: json['namaLengkap']?.toString() ?? '',
      tahunLabel: json['tahunLabel']?.toString() ?? '',
      namaFile: json['namaFile']?.toString() ?? '',
      linkPdf: json['linkPdf']?.toString() ?? '',
    );
  }
}
