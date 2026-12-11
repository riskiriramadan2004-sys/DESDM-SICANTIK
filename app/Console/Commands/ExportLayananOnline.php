<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;

class ExportLayananOnline extends Command
{
    protected $signature = 'bi:export-layanan';

    protected $description = 'ETL data Layanan Online untuk analisis BI';

    public function handle(): int
    {
        $this->info('Memulai proses ETL Layanan Online...');

        // EXTRACT: mengambil data dari MySQL
        $data = DB::table('layanans')
            ->leftJoin(
                'pengajuan_layanans',
                'layanans.id',
                '=',
                'pengajuan_layanans.layanan_id'
            )
            ->select(
                'layanans.id as layanan_id',
                'layanans.nama as nama_layanan',
                'layanans.status as layanan_aktif',
                'pengajuan_layanans.id as pengajuan_id',
                'pengajuan_layanans.status as status_pengajuan',
                'pengajuan_layanans.created_at as tanggal_pengajuan'
            )
            ->orderBy('layanans.id')
            ->get();

        // TRANSFORM: membersihkan dan mengolah data
        $hasil = [];

        foreach ($data as $row) {
            $hasil[] = [
                'layanan_id' => $row->layanan_id,
                'nama_layanan' => trim($row->nama_layanan),
                'layanan_aktif' => $row->layanan_aktif ? 'Aktif' : 'Tidak Aktif',
                'pengajuan_id' => $row->pengajuan_id ?? '',
                'status_pengajuan' => $row->status_pengajuan
                    ? trim($row->status_pengajuan)
                    : 'Belum Ada Pengajuan',
                'tanggal_pengajuan' => $row->tanggal_pengajuan ?? '',
                'jumlah_pengajuan' => $row->pengajuan_id ? 1 : 0,
            ];
        }

        // LOAD: menyimpan hasil ETL ke file CSV
        $folder = storage_path('app/bi');

        File::ensureDirectoryExists($folder);

        $path = $folder . '/dataset_layanan_online.csv';

        $file = fopen($path, 'w');

        if ($file === false) {
            $this->error('Gagal membuat file CSV.');
            return self::FAILURE;
        }

        // BOM agar karakter CSV terbaca baik di Excel
        fwrite($file, "\xEF\xBB\xBF");

        $header = [
            'layanan_id',
            'nama_layanan',
            'layanan_aktif',
            'pengajuan_id',
            'status_pengajuan',
            'tanggal_pengajuan',
            'jumlah_pengajuan',
        ];

        fputcsv($file, $header, ';');

        foreach ($hasil as $row) {
            fputcsv($file, $row, ';');
        }

        fclose($file);

        $this->info('ETL berhasil dijalankan!');
        $this->info('Jumlah baris: ' . count($hasil));
        $this->info('File: ' . $path);

        return self::SUCCESS;
    }
}
