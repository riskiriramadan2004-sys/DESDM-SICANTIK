<?php

namespace App\Services;

use App\Models\Pengaduan;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class PengaduanWarehouseService
{
    /**
     * Sinkronisasi satu pengaduan ke data warehouse.
     */
    public function sync(Pengaduan $pengaduan): void
    {
        DB::transaction(function () use ($pengaduan) {
            $kategori = trim((string) $pengaduan->kategori);
            $status = trim((string) $pengaduan->status);
            $now = now();

            if ($kategori === '') {
                throw new RuntimeException('Kategori pengaduan kosong.');
            }

            // Pastikan kategori tersedia pada tabel dimensi.
            DB::table('dim_kategori_pengaduan')->insertOrIgnore([
                'nama_kategori' => $kategori,
                'created_at' => $now,
                'updated_at' => $now,
            ]);

            // Pastikan status tersedia pada tabel dimensi.
            DB::table('dim_status_pengaduan')->insertOrIgnore([
                'nama_status' => $status,
                'created_at' => $now,
                'updated_at' => $now,
            ]);

            // Ambil primary key kategori.
            $kategoriKey = DB::table('dim_kategori_pengaduan')
                ->where('nama_kategori', $kategori)
                ->value('kategori_key');

            // Ambil primary key status.
            $statusKey = DB::table('dim_status_pengaduan')
                ->where('nama_status', $status)
                ->value('status_key');

            if (!$kategoriKey || !$statusKey) {
                throw new RuntimeException(
                    'Dimensi kategori atau status tidak ditemukan.'
                );
            }

            // Sinkronisasi fakta pengaduan.
            DB::table('fact_pengaduan')->updateOrInsert(
                ['pengaduan_id' => $pengaduan->id],
                [
                    'kategori_key' => $kategoriKey,
                    'status_key' => $statusKey,
                    'tanggal_pengaduan' => $pengaduan->created_at,
                    'jumlah_pengaduan' => 1,
                    'updated_at' => $now,
                ]
            );
        });
    }

    /**
     * Menghapus fakta ketika pengaduan dihapus.
     */
    public function delete(int $pengaduanId): void
    {
        DB::table('fact_pengaduan')
            ->where('pengaduan_id', $pengaduanId)
            ->delete();
    }
}
