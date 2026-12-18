<?php

namespace App\Console\Commands;

use Carbon\Carbon;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Throwable;

class LoadKepegawaianWarehouse extends Command
{
    protected $signature = 'bi:load-kepegawaian';

    protected $description = 'ETL Data Warehouse Kepegawaian SiCANTIK';

    public function handle(): int
    {
        $this->info('Memulai ETL Data Mart Kepegawaian...');

        try {
            $snapshot = now()->toDateString();

            DB::transaction(function () use ($snapshot) {

                // 1. EXTRACT: mengambil data dari tabel operasional.
                $pegawais = DB::table('pegawais')
                    ->orderBy('id')
                    ->get();

                $this->info('Jumlah data sumber: ' . $pegawais->count());

                // Helper untuk membersihkan nilai teks.
                $clean = function ($value) {
                    if ($value === null) {
                        return null;
                    }

                    $value = trim((string) $value);

                    return $value === '' ? null : $value;
                };

                // Helper untuk memasukkan atau mengambil key dimensi.
                $loadDimension = function (
                    string $table,
                    string $key,
                    string $column,
                    $value
                ) use ($clean) {
                    $value = $clean($value);

                    if ($value === null) {
                        return null;
                    }

                    DB::table($table)->updateOrInsert(
                        [$column => $value],
                        [
                            'updated_at' => now(),
                            'created_at' => now(),
                        ]
                    );

                    return DB::table($table)
                        ->where($column, $value)
                        ->value($key);
                };

                // 2. TRANSFORM & LOAD: dimensi dan fakta.
                foreach ($pegawais as $pegawai) {

                    // DIMENSI PEGAWAI
                    DB::table('dim_pegawai')->updateOrInsert(
                        ['pegawai_id' => $pegawai->id],
                        [
                            'updated_at' => now(),
                            'created_at' => now(),
                        ]
                    );

                    $pegawaiKey = DB::table('dim_pegawai')
                        ->where('pegawai_id', $pegawai->id)
                        ->value('pegawai_key');

                    // DIMENSI JENIS KELAMIN
                    $genderKey = $loadDimension(
                        'dim_jenis_kelamin',
                        'gender_key',
                        'jenis_kelamin',
                        $pegawai->jenis_kelamin
                    );

                    // DIMENSI PENDIDIKAN
                    $pendidikanKey = $loadDimension(
                        'dim_pendidikan',
                        'pendidikan_key',
                        'pendidikan_terakhir',
                        $pegawai->pendidikan_terakhir
                    );

                    // DIMENSI STATUS KEPEGAWAIAN
                    $statusKepegawaianKey = $loadDimension(
                        'dim_status_kepegawaian',
                        'status_kepegawaian_key',
                        'status_kepegawaian',
                        $pegawai->status_kepegawaian
                    );

                    // DIMENSI STATUS PEGAWAI
                    $statusPegawaiKey = $loadDimension(
                        'dim_status_pegawai',
                        'status_pegawai_key',
                        'status_pegawai',
                        $pegawai->status_pegawai
                    );

                    // DIMENSI UNIT KERJA
                    $unitKerjaKey = $loadDimension(
                        'dim_unit_kerja',
                        'unit_kerja_key',
                        'unit_kerja',
                        $pegawai->unit_kerja
                    );

                    // DIMENSI JABATAN
                    $jabatan = $clean($pegawai->jabatan);
                    $jenisJabatan = $clean($pegawai->jenis_jabatan);

                    $jabatanKey = null;

                    if ($jabatan !== null) {
                        DB::table('dim_jabatan')->updateOrInsert(
                            [
                                'jabatan' => $jabatan,
                                'jenis_jabatan' => $jenisJabatan,
                            ],
                            [
                                'updated_at' => now(),
                                'created_at' => now(),
                            ]
                        );

                        $jabatanKey = DB::table('dim_jabatan')
                            ->where('jabatan', $jabatan)
                            ->where('jenis_jabatan', $jenisJabatan)
                            ->value('jabatan_key');
                    }

                    // TRANSFORM: menghitung umur.
                    $umur = null;

                    if ($pegawai->tanggal_lahir) {
                        $umur = (int) Carbon::parse(
                            $pegawai->tanggal_lahir
                        )->diffInYears(Carbon::parse($snapshot));
                    }

                    // TRANSFORM: menghitung masa kerja.
                    $masaKerja = null;

                    if ($pegawai->tanggal_mulai_kerja) {
                        $masaKerja = (int) Carbon::parse(
                            $pegawai->tanggal_mulai_kerja
                        )->diffInYears(Carbon::parse($snapshot));
                    }

                    // 3. LOAD: menyimpan fakta ke Data Mart.
                    DB::table('fact_kepegawaian')->updateOrInsert(
                        [
                            'pegawai_key' => $pegawaiKey,
                            'tanggal_snapshot' => $snapshot,
                        ],
                        [
                            'gender_key' => $genderKey,
                            'pendidikan_key' => $pendidikanKey,
                            'status_kepegawaian_key' => $statusKepegawaianKey,
                            'status_pegawai_key' => $statusPegawaiKey,
                            'unit_kerja_key' => $unitKerjaKey,
                            'jabatan_key' => $jabatanKey,

                            'tanggal_lahir' => $pegawai->tanggal_lahir,
                            'tanggal_mulai_kerja' => $pegawai->tanggal_mulai_kerja,
                            'tanggal_mulai_jabatan' => $pegawai->tanggal_mulai_jabatan,
                            'tanggal_pensiun' => $pegawai->tanggal_pensiun,

                            'batas_usia_pensiun' => $pegawai->batas_usia_pensiun,
                            'umur_tahun' => $umur,
                            'masa_kerja_tahun' => $masaKerja,

                            'jumlah_pegawai' => 1,

                            'updated_at' => now(),
                            'created_at' => now(),
                        ]
                    );
                }
            });

            $this->info('ETL Kepegawaian berhasil dijalankan!');

            $this->table(
                ['Tabel Data Mart', 'Jumlah Data'],
                [
                    ['dim_pegawai', DB::table('dim_pegawai')->count()],
                    ['dim_jenis_kelamin', DB::table('dim_jenis_kelamin')->count()],
                    ['dim_pendidikan', DB::table('dim_pendidikan')->count()],
                    ['dim_status_kepegawaian', DB::table('dim_status_kepegawaian')->count()],
                    ['dim_status_pegawai', DB::table('dim_status_pegawai')->count()],
                    ['dim_unit_kerja', DB::table('dim_unit_kerja')->count()],
                    ['dim_jabatan', DB::table('dim_jabatan')->count()],
                    ['fact_kepegawaian', DB::table('fact_kepegawaian')->count()],
                ]
            );

            return self::SUCCESS;

        } catch (Throwable $e) {
            $this->error('ETL Kepegawaian gagal: ' . $e->getMessage());

            return self::FAILURE;
        }
    }
}
