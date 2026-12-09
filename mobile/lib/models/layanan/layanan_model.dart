
class BidangLayananModel {
  final int? id;
  final String? nama;
  final String? deskripsi;
  final bool status;

  BidangLayananModel({
    this.id,
    this.nama,
    this.deskripsi,
    this.status = false,
  });

  factory BidangLayananModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return BidangLayananModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      nama: json['nama']?.toString(),
      deskripsi: json['deskripsi']?.toString(),
      status: json['status'] == true ||
          json['status'] == 1 ||
          json['status'] == '1',
    );
  }
}

class LayananModel {
  final int? id;
  final int? bidangLayananId;
  final String? nomorLayanan;
  final String? nama;
  final String? deskripsi;
  final bool status;
  final BidangLayananModel? bidangLayanan;

  LayananModel({
    this.id,
    this.bidangLayananId,
    this.nomorLayanan,
    this.nama,
    this.deskripsi,
    this.status = false,
    this.bidangLayanan,
  });

  factory LayananModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return LayananModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      bidangLayananId: int.tryParse(
        json['bidang_layanan_id']?.toString() ?? '',
      ),
      nomorLayanan: json['nomor_layanan']?.toString(),
      nama: json['nama']?.toString(),
      deskripsi: json['deskripsi']?.toString(),
      status: json['status'] == true ||
          json['status'] == 1 ||
          json['status'] == '1',
      bidangLayanan: json['bidang_layanan'] is Map
          ? BidangLayananModel.fromJson(
              Map<String, dynamic>.from(
                json['bidang_layanan'],
              ),
            )
          : null,
    );
  }
}
