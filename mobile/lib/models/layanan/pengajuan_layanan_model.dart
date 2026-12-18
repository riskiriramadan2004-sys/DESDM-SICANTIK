
import 'layanan_model.dart';

class PengajuanLayananModel {
  final int? id;
  final int? layananId;
  final String? nomorPengajuan;
  final String? jenisPemohon;
  final String? namaLengkap;
  final String? namaInstansi;
  final String? nomorHp;
  final String? alamat;
  final String? keperluan;
  final String? status;
  final String? catatanPetugas;
  final String? createdAt;
  final String? updatedAt;
  final LayananModel? layanan;

  PengajuanLayananModel({
    this.id,
    this.layananId,
    this.nomorPengajuan,
    this.jenisPemohon,
    this.namaLengkap,
    this.namaInstansi,
    this.nomorHp,
    this.alamat,
    this.keperluan,
    this.status,
    this.catatanPetugas,
    this.createdAt,
    this.updatedAt,
    this.layanan,
  });

  factory PengajuanLayananModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PengajuanLayananModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      layananId: int.tryParse(
        json['layanan_id']?.toString() ?? '',
      ),
      nomorPengajuan: json['nomor_pengajuan']?.toString(),
      jenisPemohon: json['jenis_pemohon']?.toString(),
      namaLengkap: json['nama_lengkap']?.toString(),
      namaInstansi: json['nama_instansi']?.toString(),
      nomorHp: json['nomor_hp']?.toString(),
      alamat: json['alamat']?.toString(),
      keperluan: json['keperluan']?.toString(),
      status: json['status']?.toString(),
      catatanPetugas: json['catatan_petugas']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      layanan: json['layanan'] is Map
          ? LayananModel.fromJson(
              Map<String, dynamic>.from(json['layanan']),
            )
          : null,
    );
  }
}
