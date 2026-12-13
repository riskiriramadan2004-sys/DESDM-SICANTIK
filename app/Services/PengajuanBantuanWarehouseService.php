<?php

namespace App\Services;

use App\Models\PengajuanBantuan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class PengajuanBantuanWarehouseService
{
    public function sync(PengajuanBantuan $pengajuan): void
    {
        DB::transaction(function () use ($pengajuan) {

            $kabupatenKota = trim($pengajuan->kabupaten_kota);

            // Simpan atau ambil dimensi wilayah.
            $wilayahKey = DB::table('dim_wilayah_bantuan')
                ->where('kabupaten_kota', $kabupatenKota)
                ->value('wilayah_key');

            if (!$wilayahKey) {
                $wilayahKey = DB::table('dim_wilayah_bantuan')
                    ->insertGetId([
                        'kabupaten_kota' => $kabupatenKota,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
            }

            // Normalisasi status.
            $status = $this->normalizeStatus($pengajuan->status);

            // Simpan atau ambil dimensi status.
            $statusKey = DB::table('dim_status_bantuan')
                ->where('nama_status', $status)
                ->value('status_key');

            if (!$statusKey) {
                $statusKey = DB::table('dim_status_bantuan')
                    ->insertGetId([
                        'nama_status' => $status,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
            }

 
// Ambil fakta yang sudah ada.
$faktaLama = DB::table('fact_pengajuan_bantuan')
    ->where('pengajuan_bantuan_id', $pengajuan->id)
    ->first();

// Simpan atau perbarui fakta pengajuan.
    DB::table('fact_pengajuan_bantuan')
        ->updateOrInsert(
            [
                'pengajuan_bantuan_id' => $pengajuan->id,
            ],
            [
                'wilayah_key' => $wilayahKey,
                'status_key' => $statusKey,
                'tanggal_pengajuan' => $pengajuan->created_at
                    ? $pengajuan->created_at->toDateString()
                    : now()->toDateString(),
                'jumlah_pengajuan' => 1,
                'created_at' => $faktaLama?->created_at ?? now(),
                'updated_at' => now(),
            ]
        );
      }); 
    }

    private function normalizeStatus(?string $status): string
    {
        $normalized = Str::lower(trim((string) $status));
        $normalized = str_replace('_', ' ', $normalized);
        $normalized = preg_replace('/\s+/', ' ', $normalized);

        $statusMap = [
            'menunggu verifikasi' => 'Menunggu Verifikasi',
            'diverifikasi' => 'Diverifikasi',
            'disetujui' => 'Disetujui',
            'ditolak' => 'Ditolak',
        ];

        return $statusMap[$normalized] ?? Str::ucfirst($normalized);
    }
}
