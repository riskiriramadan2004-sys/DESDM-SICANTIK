<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;

class BiKepegawaianController extends Controller
{
    public function index()
    {
        // Total pegawai pada snapshot terbaru.
        $snapshot = DB::table('fact_kepegawaian')
            ->max('tanggal_snapshot');

        $baseQuery = DB::table('fact_kepegawaian')
            ->where('tanggal_snapshot', $snapshot);

        $totalPegawai = (clone $baseQuery)->sum('jumlah_pegawai');

        // Statistik berdasarkan jenis kelamin.
        $gender = (clone $baseQuery)
            ->join(
                'dim_jenis_kelamin',
                'fact_kepegawaian.gender_key',
                '=',
                'dim_jenis_kelamin.gender_key'
            )
            ->select(
                'dim_jenis_kelamin.jenis_kelamin as label',
                DB::raw('SUM(fact_kepegawaian.jumlah_pegawai) as total')
            )
            ->groupBy('dim_jenis_kelamin.jenis_kelamin')
            ->get();

        // Statistik berdasarkan pendidikan.
        $pendidikan = (clone $baseQuery)
            ->join(
                'dim_pendidikan',
                'fact_kepegawaian.pendidikan_key',
                '=',
                'dim_pendidikan.pendidikan_key'
            )
            ->select(
                'dim_pendidikan.pendidikan_terakhir as label',
                DB::raw('SUM(fact_kepegawaian.jumlah_pegawai) as total')
            )
            ->groupBy('dim_pendidikan.pendidikan_terakhir')
            ->get();

        // Statistik berdasarkan status pegawai.
        $status = (clone $baseQuery)
            ->join(
                'dim_status_pegawai',
                'fact_kepegawaian.status_pegawai_key',
                '=',
                'dim_status_pegawai.status_pegawai_key'
            )
            ->select(
                'dim_status_pegawai.status_pegawai as label',
                DB::raw('SUM(fact_kepegawaian.jumlah_pegawai) as total')
            )
            ->groupBy('dim_status_pegawai.status_pegawai')
            ->get();

        // Statistik berdasarkan status kepegawaian.
        $statusKepegawaian = (clone $baseQuery)
            ->join(
                'dim_status_kepegawaian',
                'fact_kepegawaian.status_kepegawaian_key',
                '=',
                'dim_status_kepegawaian.status_kepegawaian_key'
            )
            ->select(
                'dim_status_kepegawaian.status_kepegawaian as label',
                DB::raw('SUM(fact_kepegawaian.jumlah_pegawai) as total')
            )
            ->groupBy('dim_status_kepegawaian.status_kepegawaian')
            ->get();

        // Statistik berdasarkan unit kerja.
        $unitKerja = (clone $baseQuery)
            ->join(
                'dim_unit_kerja',
                'fact_kepegawaian.unit_kerja_key',
                '=',
                'dim_unit_kerja.unit_kerja_key'
            )
            ->select(
                'dim_unit_kerja.unit_kerja as label',
                DB::raw('SUM(fact_kepegawaian.jumlah_pegawai) as total')
            )
            ->groupBy('dim_unit_kerja.unit_kerja')
            ->orderByDesc('total')
            ->get();

        // Rata-rata umur pegawai.
        $rataRataUmur = (clone $baseQuery)
            ->whereNotNull('umur_tahun')
            ->avg('umur_tahun');

        // Rata-rata masa kerja.
        $rataRataMasaKerja = (clone $baseQuery)
            ->whereNotNull('masa_kerja_tahun')
            ->avg('masa_kerja_tahun');

        // Distribusi kelompok umur.
        $kelompokUmur = (clone $baseQuery)
            ->selectRaw("
                CASE
                    WHEN umur_tahun < 30 THEN '< 30 Tahun'
                    WHEN umur_tahun BETWEEN 30 AND 39 THEN '30–39 Tahun'
                    WHEN umur_tahun BETWEEN 40 AND 49 THEN '40–49 Tahun'
                    WHEN umur_tahun BETWEEN 50 AND 59 THEN '50–59 Tahun'
                    ELSE '60 Tahun ke Atas'
                END as label,
                SUM(jumlah_pegawai) as total
            ")
            ->whereNotNull('umur_tahun')
            ->groupBy('label')
            ->orderBy('label')
            ->get();

        return view('admin.bi-kepegawaian.index', compact(
            'snapshot',
            'totalPegawai',
            'gender',
            'pendidikan',
            'status',
            'statusKepegawaian',
            'unitKerja',
            'rataRataUmur',
            'rataRataMasaKerja',
            'kelompokUmur'
        ));
    }
}
