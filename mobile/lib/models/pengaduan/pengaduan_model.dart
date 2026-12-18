
class PengaduanModel {
  final int? id;
  final String? nomorPengaduan;
  final String namaLengkap;
  final String nomorHp;
  final String kategori;
  final String judul;
  final String isiPengaduan;
  final String? foto;
  final String? dokumen;
  final String status;
  final String? tanggapan;
  final DateTime? createdAt;

  PengaduanModel({
    this.id,
    this.nomorPengaduan,
    required this.namaLengkap,
    required this.nomorHp,
    required this.kategori,
    required this.judul,
    required this.isiPengaduan,
    this.foto,
    this.dokumen,
    required this.status,
    this.tanggapan,
    this.createdAt,
  });

  factory PengaduanModel.fromJson(Map<String, dynamic> json) {
    return PengaduanModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      nomorPengaduan: json['nomor_pengaduan']?.toString(),
      namaLengkap: json['nama_lengkap']?.toString() ?? '',
      nomorHp: json['nomor_hp']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      isiPengaduan: json['isi_pengaduan']?.toString() ?? '',
      foto: json['foto']?.toString(),
      dokumen: json['dokumen']?.toString(),
      status: json['status']?.toString() ?? 'Baru',
      tanggapan: json['tanggapan']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor_pengaduan': nomorPengaduan,
      'nama_lengkap': namaLengkap,
      'nomor_hp': nomorHp,
      'kategori': kategori,
      'judul': judul,
      'isi_pengaduan': isiPengaduan,
      'foto': foto,
      'dokumen': dokumen,
      'status': status,
      'tanggapan': tanggapan,
    };
  }
}
