<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\PengajuanBantuan;
use App\Models\PengajuanLayanan;
use App\Models\Layanan;
use App\Models\Pengaduan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MonitoringController extends Controller
{
    /**
     * Halaman utama monitoring.
     */
    public function index()
    {
        return view('admin.monitoring.index');
    }

    /**
     * Monitoring Pengajuan Bantuan.
     */
 

    /**
     * Monitoring Pengajuan Bantuan Listrik
     * + Business Intelligence Data Warehouse.
     */
    public function bantuan(Request $request)
    {
        // ==========================================
        // 1. DATA MONITORING PENGAJUAN
        // ==========================================

        $query = PengajuanBantuan::query();

        if ($request->filled('nomor_pengajuan')) {
            $query->where(
                'nomor_pengajuan',
                'like',
                '%' . $request->nomor_pengajuan . '%'
            );
        }

        if ($request->filled('kabupaten_kota')) {
            $query->where(
                'kabupaten_kota',
                $request->kabupaten_kota
            );
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate(
                'created_at',
                '>=',
                $request->tanggal_mulai
            );
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate(
                'created_at',
                '<=',
                $request->tanggal_akhir
            );
        }

        $pengajuan = $query
            ->latest()
            ->paginate(10)
            ->withQueryString();

        // ==========================================
        // 2. DATA FILTER
        // ==========================================

        $daftarWilayah = DB::table('dim_wilayah_bantuan')
            ->orderBy('kabupaten_kota')
            ->pluck('kabupaten_kota');

        $daftarStatus = DB::table('dim_status_bantuan')
            ->orderBy('nama_status')
            ->pluck('nama_status');

        // ==========================================
        // 3. QUERY DASAR DATA WAREHOUSE
        // ==========================================

        $filteredFacts = function () use ($request) {
            $query = DB::table('fact_pengajuan_bantuan as fp')
                ->join(
                    'dim_wilayah_bantuan as dw',
                    'fp.wilayah_key',
                    '=',
                    'dw.wilayah_key'
                )
                ->join(
                    'dim_status_bantuan as ds',
                    'fp.status_key',
                    '=',
                    'ds.status_key'
                )
                ->join(
                    'pengajuan_bantuan as pb',
                    'fp.pengajuan_bantuan_id',
                    '=',
                    'pb.id'
                );

            if ($request->filled('nomor_pengajuan')) {
                $query->where(
                    'pb.nomor_pengajuan',
                    'like',
                    '%' . $request->nomor_pengajuan . '%'
                );
            }

            if ($request->filled('kabupaten_kota')) {
                $query->where(
                    'dw.kabupaten_kota',
                    $request->kabupaten_kota
                );
            }

            if ($request->filled('status')) {
                $query->where(
                    'ds.nama_status',
                    $request->status
                );
            }

            if ($request->filled('tanggal_mulai')) {
                $query->whereDate(
                    'fp.tanggal_pengajuan',
                    '>=',
                    $request->tanggal_mulai
                );
            }

            if ($request->filled('tanggal_akhir')) {
                $query->whereDate(
                    'fp.tanggal_pengajuan',
                    '<=',
                    $request->tanggal_akhir
                );
            }

            return $query;
        };

        // ==========================================
        // 4. KPI BUSINESS INTELLIGENCE
        // ==========================================

        $totalPengajuan = (int) $filteredFacts()
            ->sum('fp.jumlah_pengajuan');

        $menungguVerifikasi = (int) $filteredFacts()
            ->where('ds.nama_status', 'Menunggu Verifikasi')
            ->sum('fp.jumlah_pengajuan');

        $disetujui = (int) $filteredFacts()
            ->where('ds.nama_status', 'Disetujui')
            ->sum('fp.jumlah_pengajuan');

        $ditolak = (int) $filteredFacts()
            ->where('ds.nama_status', 'Ditolak')
            ->sum('fp.jumlah_pengajuan');

        // ==========================================
        // 5. ANALISIS BERDASARKAN WILAYAH
        // ==========================================

        $pengajuanPerWilayah = $filteredFacts()
            ->select('dw.kabupaten_kota')
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupBy('dw.kabupaten_kota')
            ->orderBy('dw.kabupaten_kota')
            ->get();

        // ==========================================
        // 6. ANALISIS BERDASARKAN STATUS
        // ==========================================

        $pengajuanPerStatus = $filteredFacts()
            ->select('ds.nama_status')
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupBy('ds.nama_status')
            ->orderBy('ds.nama_status')
            ->get();

        // ==========================================
        // 7. ANALISIS TREN PENGAJUAN
        // ==========================================

        $trenPengajuan = $filteredFacts()
            ->selectRaw(
                'DATE(fp.tanggal_pengajuan) as tanggal'
            )
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupByRaw('DATE(fp.tanggal_pengajuan)')
            ->orderBy('tanggal')
            ->get();

        // ==========================================
        // 8. KIRIM DATA KE HALAMAN BLADE
        // ==========================================

        return view(
            'admin.monitoring.bantuan',
            compact(
                'pengajuan',
                'daftarWilayah',
                'daftarStatus',
                'totalPengajuan',
                'menungguVerifikasi',
                'disetujui',
                'ditolak',
                'pengajuanPerWilayah',
                'pengajuanPerStatus',
                'trenPengajuan'
            )
        );
    }



    /**
     * Detail monitoring pengajuan bantuan.
     */
    public function bantuanDetail(
        PengajuanBantuan $pengajuanBantuan
    ) {
        $pengajuanBantuan->load('riwayat');

        return view(
            'admin.monitoring.bantuan-detail',
            compact('pengajuanBantuan')
        );
    }

    /**
     * Monitoring Pengajuan Layanan Online
     * + Business Intelligence Data Warehouse.
     */
    public function layanan(Request $request)
    {
        // ==========================================
        // VALIDASI FILTER TANGGAL
        // ==========================================

        $request->validate([
            'tanggal_mulai' => ['nullable', 'date'],
            'tanggal_akhir' => ['nullable', 'date'],
        ], [
            'tanggal_mulai.date' => 'Format tanggal mulai tidak valid.',
            'tanggal_akhir.date' => 'Format tanggal akhir tidak valid.',
        ]);

        if (
            $request->filled('tanggal_mulai') &&
            $request->filled('tanggal_akhir') &&
            $request->tanggal_mulai > $request->tanggal_akhir
        ) {
            return back()
                ->withErrors([
                    'tanggal_akhir' => 'Tanggal akhir tidak boleh lebih kecil dari tanggal mulai.',
                ])
                ->withInput();
        }

        // ==========================================
        // 1. DATA MONITORING PENGAJUAN
        // ==========================================

        $query = PengajuanLayanan::with('layanan');

        // Filter nomor pengajuan untuk tabel saja
        if ($request->filled('nomor_pengajuan')) {
            $query->where(
                'nomor_pengajuan',
                'like',
                '%' . $request->nomor_pengajuan . '%'
            );
        }

        if ($request->filled('layanan_id')) {
            $query->where(
                'layanan_id',
                $request->layanan_id
            );
        }

        if ($request->filled('status')) {
            $query->where(
                'status',
                $request->status
            );
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate(
                'created_at',
                '>=',
                $request->tanggal_mulai
            );
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate(
                'created_at',
                '<=',
                $request->tanggal_akhir
            );
        }

        $pengajuan = $query
            ->latest()
            ->paginate(10)
            ->withQueryString();

        // Daftar layanan untuk dropdown filter
        $layanan = Layanan::orderBy('nama')->get();

        // ==========================================
        // 2. KPI MASTER LAYANAN
        // ==========================================

        $totalLayanan = DB::table('dim_layanan')->count();

        $layananAktif = DB::table('dim_layanan')
            ->where('layanan_aktif', true)
            ->count();

        // ==========================================
        // 3. QUERY DASAR DATA WAREHOUSE
        // ==========================================

        $filteredFacts = function () use ($request) {

            $query = DB::table('fact_pengajuan as fp')
                ->join(
                    'dim_layanan as dl',
                    'fp.layanan_key',
                    '=',
                    'dl.layanan_key'
                )
                ->join(
                    'dim_status as ds',
                    'fp.status_key',
                    '=',
                    'ds.status_key'
                );

            // Filter layanan
            if ($request->filled('layanan_id')) {
                $query->where(
                    'dl.layanan_id',
                    $request->layanan_id
                );
            }

            // Filter status
            if ($request->filled('status')) {
                $query->where(
                    'ds.nama_status',
                    $request->status
                );
            }

            // Filter tanggal mulai
            if ($request->filled('tanggal_mulai')) {
                $query->whereDate(
                    'fp.tanggal_pengajuan',
                    '>=',
                    $request->tanggal_mulai
                );
            }

            // Filter tanggal akhir
            if ($request->filled('tanggal_akhir')) {
                $query->whereDate(
                    'fp.tanggal_pengajuan',
                    '<=',
                    $request->tanggal_akhir
                );
            }

            return $query;
        };

        // ==========================================
        // 4. KPI BUSINESS INTELLIGENCE
        // ==========================================

        $totalPengajuan = (int) $filteredFacts()
            ->sum('fp.jumlah_pengajuan');

        $menungguVerifikasi = (int) $filteredFacts()
            ->where(
                'ds.nama_status',
                'Menunggu Verifikasi'
            )
            ->sum('fp.jumlah_pengajuan');

        // ==========================================
        // 5. ANALISIS PENGAJUAN PER LAYANAN
        // ==========================================

        $agregasiLayanan = $filteredFacts()
            ->select('fp.layanan_key')
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupBy('fp.layanan_key');

        $pengajuanPerLayanan = DB::table('dim_layanan as dl')
            ->leftJoinSub(
                $agregasiLayanan,
                'agg',
                function ($join) {
                    $join->on(
                        'dl.layanan_key',
                        '=',
                        'agg.layanan_key'
                    );
                }
            )
            ->select(
                'dl.nama_layanan',
                DB::raw(
                    'COALESCE(agg.total_pengajuan, 0) as total_pengajuan'
                )
            )
            ->orderBy('dl.nama_layanan')
            ->get();

        // ==========================================
        // 6. ANALISIS PENGAJUAN BERDASARKAN STATUS
        // ==========================================

        $agregasiStatus = $filteredFacts()
            ->select('fp.status_key')
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupBy('fp.status_key');

        $pengajuanPerStatus = DB::table('dim_status as ds')
            ->leftJoinSub(
                $agregasiStatus,
                'agg',
                function ($join) {
                    $join->on(
                        'ds.status_key',
                        '=',
                        'agg.status_key'
                    );
                }
            )
            ->select(
                'ds.nama_status',
                DB::raw(
                    'COALESCE(agg.total_pengajuan, 0) as total_pengajuan'
                )
            )
            ->orderBy('ds.nama_status')
            ->get();

        // ==========================================
        // 7. ANALISIS TREN PENGAJUAN PER TANGGAL
        // ==========================================

        $trenPengajuan = $filteredFacts()
            ->selectRaw(
                'DATE(fp.tanggal_pengajuan) as tanggal'
            )
            ->selectRaw(
                'SUM(fp.jumlah_pengajuan) as total_pengajuan'
            )
            ->groupByRaw(
                'DATE(fp.tanggal_pengajuan)'
            )
            ->orderBy('tanggal')
            ->get();

        // ==========================================
        // 8. KIRIM DATA KE HALAMAN BLADE
        // ==========================================

        return view(
            'admin.monitoring.layanan',
            compact(
                'pengajuan',
                'layanan',
                'totalLayanan',
                'layananAktif',
                'totalPengajuan',
                'menungguVerifikasi',
                'pengajuanPerLayanan',
                'pengajuanPerStatus',
                'trenPengajuan'
            )
        );
    }

    /**
     * Monitoring Pengaduan Masyarakat
     * + Business Intelligence Data Warehouse.
     */
    public function pengaduan(Request $request)
    {
        // ==========================================
        // 1. DATA MONITORING PENGADUAN
        // ==========================================

        $query = Pengaduan::query();

        if ($request->filled('nomor_pengaduan')) {
            $query->where(
                'nomor_pengaduan',
                'like',
                '%' . $request->nomor_pengaduan . '%'
            );
        }

        if ($request->filled('kategori')) {
            $query->where('kategori', $request->kategori);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate(
                'created_at',
                '>=',
                $request->tanggal_mulai
            );
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate(
                'created_at',
                '<=',
                $request->tanggal_akhir
            );
        }

        $pengaduan = $query
            ->latest()
            ->paginate(10)
            ->withQueryString();

        // Daftar kategori untuk filter
        $kategori = Pengaduan::query()
            ->whereNotNull('kategori')
            ->where('kategori', '!=', '')
            ->distinct()
            ->orderBy('kategori')
            ->pluck('kategori');

        // ==========================================
        // 2. QUERY DASAR DATA WAREHOUSE
        // ==========================================

        $filteredFacts = function () use ($request) {

            $query = DB::table('fact_pengaduan as fp')
                ->join(
                    'dim_kategori_pengaduan as dk',
                    'fp.kategori_key',
                    '=',
                    'dk.kategori_key'
                )
                ->join(
                    'dim_status_pengaduan as ds',
                    'fp.status_key',
                    '=',
                    'ds.status_key'
                )
                ->join(
                    'pengaduans as p',
                    'fp.pengaduan_id',
                    '=',
                    'p.id'
                );

            // Filter nomor pengaduan
            if ($request->filled('nomor_pengaduan')) {
                $query->where(
                    'p.nomor_pengaduan',
                    'like',
                    '%' . $request->nomor_pengaduan . '%'
                );
            }

            // Filter kategori
            if ($request->filled('kategori')) {
                $query->where(
                    'dk.nama_kategori',
                    $request->kategori
                );
            }

            // Filter status
            if ($request->filled('status')) {
                $query->where(
                    'ds.nama_status',
                    $request->status
                );
            }

            // Filter tanggal mulai
            if ($request->filled('tanggal_mulai')) {
                $query->whereDate(
                    'fp.tanggal_pengaduan',
                    '>=',
                    $request->tanggal_mulai
                );
            }

            // Filter tanggal akhir
            if ($request->filled('tanggal_akhir')) {
                $query->whereDate(
                    'fp.tanggal_pengaduan',
                    '<=',
                    $request->tanggal_akhir
                );
            }

            return $query;
        };

        // ==========================================
        // 3. KPI PENGADUAN
        // ==========================================

        $totalPengaduan = (int) $filteredFacts()
            ->sum('fp.jumlah_pengaduan');

        $pengaduanBaru = (int) $filteredFacts()
            ->where('ds.nama_status', 'Baru')
            ->sum('fp.jumlah_pengaduan');

        $pengaduanDiproses = (int) $filteredFacts()
            ->where('ds.nama_status', 'Diproses')
            ->sum('fp.jumlah_pengaduan');

        $pengaduanSelesai = (int) $filteredFacts()
            ->where('ds.nama_status', 'Selesai')
            ->sum('fp.jumlah_pengaduan');

        // ==========================================
        // 4. ANALISIS BERDASARKAN KATEGORI
        // ==========================================

        $agregasiKategori = $filteredFacts()
            ->select('fp.kategori_key')
            ->selectRaw(
                'SUM(fp.jumlah_pengaduan) as total_pengaduan'
            )
            ->groupBy('fp.kategori_key');

        $pengaduanPerKategori = DB::table(
            'dim_kategori_pengaduan as dk'
        )
            ->leftJoinSub(
                $agregasiKategori,
                'agg',
                function ($join) {
                    $join->on(
                        'dk.kategori_key',
                        '=',
                        'agg.kategori_key'
                    );
                }
            )
            ->select(
                'dk.nama_kategori',
                DB::raw(
                    'COALESCE(agg.total_pengaduan, 0) as total_pengaduan'
                )
            )
            ->orderBy('dk.nama_kategori')
            ->get();

        // ==========================================
        // 5. ANALISIS BERDASARKAN STATUS
        // ==========================================

        $agregasiStatus = $filteredFacts()
            ->select('fp.status_key')
            ->selectRaw(
                'SUM(fp.jumlah_pengaduan) as total_pengaduan'
            )
            ->groupBy('fp.status_key');

        $pengaduanPerStatus = DB::table(
            'dim_status_pengaduan as ds'
        )
            ->leftJoinSub(
                $agregasiStatus,
                'agg',
                function ($join) {
                    $join->on(
                        'ds.status_key',
                        '=',
                        'agg.status_key'
                    );
                }
            )
            ->select(
                'ds.nama_status',
                DB::raw(
                    'COALESCE(agg.total_pengaduan, 0) as total_pengaduan'
                )
            )
            ->orderBy('ds.status_key')
            ->get();

        // ==========================================
        // 6. ANALISIS TREN PENGADUAN PER TANGGAL
        // ==========================================

        $trenPengaduan = $filteredFacts()
            ->selectRaw(
                'DATE(fp.tanggal_pengaduan) as tanggal'
            )
            ->selectRaw(
                'SUM(fp.jumlah_pengaduan) as total_pengaduan'
            )
            ->groupByRaw(
                'DATE(fp.tanggal_pengaduan)'
            )
            ->orderBy('tanggal')
            ->get();

        // ==========================================
        // 7. KIRIM DATA KE HALAMAN BLADE
        // ==========================================

        return view(
            'admin.monitoring.pengaduan',
            compact(
                'pengaduan',
                'kategori',
                'totalPengaduan',
                'pengaduanBaru',
                'pengaduanDiproses',
                'pengaduanSelesai',
                'pengaduanPerKategori',
                'pengaduanPerStatus',
                'trenPengaduan'
            )
        );
    }
}
