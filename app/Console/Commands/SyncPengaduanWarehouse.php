<?php

namespace App\Console\Commands;

use App\Models\Pengaduan;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

#[\Illuminate\Console\Attributes\Signature('app:sync-pengaduan-warehouse')]
#[\Illuminate\Console\Attributes\Description('Sinkronisasi data pengaduan ke data warehouse')]
class SyncPengaduanWarehouse extends Command
{
    public function handle(): int
    {
        try {
            DB::transaction(function () {
                // 1. EXTRACT: Ambil seluruh data pengaduan
                $pengaduans = Pengaduan::orderBy('id')->get();

                // 2. TRANSFORM: Siapkan dimensi status
                $daftarStatus = ['Baru', 'Diproses', 'Selesai'];

                foreach ($daftarStatus as $status) {
                    DB::table('dim_status_pengaduan')->updateOrInsert(
                        ['nama_status' => $status],
                        ['updated_at' => now()]
                    );
                }

                // 3. TRANSFORM & LOAD: Proses kategori dan fakta
                foreach ($pengaduans as $pengaduan) {
                    $kategori = trim($pengaduan->kategori);

                    if ($kategori === '') {
                        continue;
                    }

                    // Simpan atau perbarui dimensi kategori
                    DB::table('dim_kategori_pengaduan')->updateOrInsert(
                        ['nama_kategori' => $kategori],
                        ['updated_at' => now()]
                    );

                    // Ambil key kategori
                    $kategoriKey = DB::table('dim_kategori_pengaduan')
                        ->where('nama_kategori', $kategori)
                        ->value('kategori_key');

                    // Ambil key status
                    $statusKey = DB::table('dim_status_pengaduan')
                        ->where('nama_status', $pengaduan->status)
                        ->value('status_key');

                    if (!$statusKey) {
                        throw new \RuntimeException(
                            "Status tidak dikenal: {$pengaduan->status}"
                        );
                    }

                    // Simpan atau perbarui fakta pengaduan
                    DB::table('fact_pengaduan')->updateOrInsert(
                        ['pengaduan_id' => $pengaduan->id],
                        [
                            'kategori_key' => $kategoriKey,
                            'status_key' => $statusKey,
                            'tanggal_pengaduan' => $pengaduan->created_at,
                            'jumlah_pengaduan' => 1,
                            'updated_at' => now(),
                            'created_at' => $pengaduan->created_at,
                        ]
                    );
                }
            });

            $total = DB::table('fact_pengaduan')->count();

            $this->info('ETL Pengaduan berhasil dijalankan.');
            $this->info("Total fakta pengaduan: {$total}");

            return self::SUCCESS;

        } catch (\Throwable $e) {
            $this->error('ETL gagal: ' . $e->getMessage());

            return self::FAILURE;
        }
    }
}
