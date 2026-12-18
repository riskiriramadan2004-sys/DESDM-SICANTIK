class RiwayatBantuanModel {
  final int? id;
  final int? pengajuanBantuanId;
  final String? status;
  final String? keterangan;
  final String? createdAt;
  final String? updatedAt;

  RiwayatBantuanModel({
    this.id,
    this.pengajuanBantuanId,
    this.status,
    this.keterangan,
    this.createdAt,
    this.updatedAt,
  });

  factory RiwayatBantuanModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return RiwayatBantuanModel(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),
      pengajuanBantuanId: json['pengajuan_bantuan_id'] == null
          ? null
          : int.tryParse(
              json['pengajuan_bantuan_id'].toString(),
            ),
      status: json['status']?.toString(),
      keterangan: json['keterangan']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}