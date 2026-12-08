import 'riwayat_bantuan_model.dart';

class BantuanModel {
  final int? id;
  final String? nomorPengajuan;
  final String? nik;
  final String? namaLengkap;
  final String? nomorKk;
  final String? nomorHp;
  final String? alamat;
  final String? desaKelurahan;
  final String? kecamatan;
  final String? kabupatenKota;
  final String? provinsi;
  final String? statusKepemilikanRumah;
  final String? kondisiRumah;
  final String? sumberListrik;
  final String? dayaListrik;
  final String? alasanPengajuan;
  final String? dokumenKtp;
  final String? dokumenKk;
  final String? dokumenPendukung;
  final String? status;
  final String? catatanPetugas;
  final String? createdAt;
  final String? updatedAt;
  final List<RiwayatBantuanModel> riwayat;

  BantuanModel({
    this.id,
    this.nomorPengajuan,
    this.nik,
    this.namaLengkap,
    this.nomorKk,
    this.nomorHp,
    this.alamat,
    this.desaKelurahan,
    this.kecamatan,
    this.kabupatenKota,
    this.provinsi,
    this.statusKepemilikanRumah,
    this.kondisiRumah,
    this.sumberListrik,
    this.dayaListrik,
    this.alasanPengajuan,
    this.dokumenKtp,
    this.dokumenKk,
    this.dokumenPendukung,
    this.status,
    this.catatanPetugas,
    this.createdAt,
    this.updatedAt,
    this.riwayat = const [],
  });

  factory BantuanModel.fromJson(Map<String, dynamic> json) {
    return BantuanModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      nomorPengajuan: json['nomor_pengajuan']?.toString(),
      nik: json['nik']?.toString(),
      namaLengkap: json['nama_lengkap']?.toString(),
      nomorKk: json['nomor_kk']?.toString(),
      nomorHp: json['nomor_hp']?.toString(),
      alamat: json['alamat']?.toString(),
      desaKelurahan: json['desa_kelurahan']?.toString(),
      kecamatan: json['kecamatan']?.toString(),
      kabupatenKota: json['kabupaten_kota']?.toString(),
      provinsi: json['provinsi']?.toString(),
      statusKepemilikanRumah:
          json['status_kepemilikan_rumah']?.toString(),
      kondisiRumah: json['kondisi_rumah']?.toString(),
      sumberListrik: json['sumber_listrik']?.toString(),
      dayaListrik: json['daya_listrik']?.toString(),
      alasanPengajuan: json['alasan_pengajuan']?.toString(),
      dokumenKtp: json['dokumen_ktp']?.toString(),
      dokumenKk: json['dokumen_kk']?.toString(),
      dokumenPendukung: json['dokumen_pendukung']?.toString(),
      status: json['status']?.toString(),
      catatanPetugas: json['catatan_petugas']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      riwayat: (json['riwayat'] as List<dynamic>?)
              ?.map(
                (item) => RiwayatBantuanModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList() ??
          [],
    );
  }
}
