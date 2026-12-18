<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class LoadLayananWarehouse extends Command
{
    protected $signature = 'bi:load-warehouse';

    protected $description = 'Memuat data Layanan Online ke Data Warehouse BI';

    public function handle(): int
    {
        $this->info('Memulai ETL Data Warehouse Layanan Online...');

        DB::transaction(function () {

            // 1. LOAD DIMENSI LAYANAN
            $layanans = DB::table('layanans')->get();

            foreach ($layanans as $layanan) {
                DB::table('dim_layanan')->updateOrInsert(
                    ['layanan_id' => $layanan->id],
                    [
                        'nama_layanan' => trim($layanan->nama),
                        'layanan_aktif' => (bool) $layanan->status,
                        'updated_at' => now(),
                        'created_at' => now(),
                    ]
                );
            }

            // 2. LOAD DIMENSI STATUS
            $statuses = DB::table('pengajuan_layanans')
                ->whereNotNull('status')
                ->distinct()
                ->pluck('status');

            foreach ($statuses as $status) {
                DB::table('dim_status')->updateOrInsert(
                    ['nama_status' => trim($status)],
                    [
                        'updated_at' => now(),
                        'created_at' => now(),
                    ]
                );
            }

            // 3. LOAD FAKTA PENGAJUAN
            $pengajuans = DB::table('pengajuan_layanans')->get();

            foreach ($pengajuans as $pengajuan) {

                $layanan = DB::table('dim_layanan')
                    ->where('layanan_id', $pengajuan->layanan_id)
                    ->first();

                $status = DB::table('dim_status')
                    ->where('nama_status', trim($pengajuan->status))
                    ->first();

                if (!$layanan || !$status || !$pengajuan->created_at) {
                    throw new \RuntimeException(
                        'Data pengajuan ID ' . $pengajuan->id .
                        ' tidak memiliki dimensi yang lengkap.'
                    );
                }

                DB::table('fact_pengajuan')->updateOrInsert(
                    ['pengajuan_id' => $pengajuan->id],
                    [
                        'layanan_key' => $layanan->layanan_key,
                        'status_key' => $status->status_key,
                        'tanggal_pengajuan' => $pengajuan->created_at,
                        'jumlah_pengajuan' => 1,
                        'updated_at' => now(),
                        'created_at' => now(),
                    ]
                );
            }
        });

        $this->info('ETL Data Warehouse berhasil!');

        $this->table(
            ['Tabel', 'Jumlah Data'],
            [
                ['dim_layanan', DB::table('dim_layanan')->count()],
                ['dim_status', DB::table('dim_status')->count()],
                ['fact_pengajuan', DB::table('fact_pengajuan')->count()],
            ]
        );

        return self::SUCCESS;
    }
}
