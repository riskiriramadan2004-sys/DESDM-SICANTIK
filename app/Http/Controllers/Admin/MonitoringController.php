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
    public function bantuan(Request $request)
    {
        $query = PengajuanBantuan::query();

        if ($request->filled('nomor_pengajuan')) {
            $query->where(
                'nomor_pengajuan',
                'like',
                '%' . $request->nomor_pengajuan . '%'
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

        return view(
            'admin.monitoring.bantuan',
            compact('pengajuan')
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
        // 1. DATA MONITORING PENGAJUAN
        // ==========================================

        $query = PengajuanLayanan::with('layanan');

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
        // 2. KPI BUSINESS INTELLIGENCE
        // SUMBER: DATA WAREHOUSE
        // ==========================================

        $totalLayanan = DB::table('dim_layanan')->count();

        $layananAktif = DB::table('dim_layanan')
            ->where('layanan_aktif', true)
            ->count();

        $totalPengajuan = (int) DB::table('fact_pengajuan')
            ->sum('jumlah_pengajuan');

        $menungguVerifikasi = (int) DB::table('fact_pengajuan as fp')
            ->join(
                'dim_status as ds',
                'fp.status_key',
                '=',
                'ds.status_key'
            )
            ->where('ds.nama_status', 'Menunggu Verifikasi')
            ->sum('fp.jumlah_pengajuan');


        // ==========================================
        // 3. ANALISIS PENGAJUAN PER LAYANAN
        // ==========================================

        $pengajuanPerLayanan = DB::table('dim_layanan as dl')
            ->leftJoin(
                'fact_pengajuan as fp',
                'dl.layanan_key',
                '=',
                'fp.layanan_key'
            )
            ->select(
                'dl.nama_layanan',
                DB::raw(
                    'COALESCE(SUM(fp.jumlah_pengajuan), 0) as total_pengajuan'
                )
            )
            ->groupBy(
                'dl.layanan_key',
                'dl.nama_layanan'
            )
            ->orderBy('dl.nama_layanan')
            ->get();


        // ==========================================
        // 4. ANALISIS PENGAJUAN BERDASARKAN STATUS
        // ==========================================

        $pengajuanPerStatus = DB::table('dim_status as ds')
            ->leftJoin(
                'fact_pengajuan as fp',
                'ds.status_key',
                '=',
                'fp.status_key'
            )
            ->select(
                'ds.nama_status',
                DB::raw(
                    'COALESCE(SUM(fp.jumlah_pengajuan), 0) as total_pengajuan'
                )
            )
            ->groupBy(
                'ds.status_key',
                'ds.nama_status'
            )
            ->orderBy('ds.nama_status')
            ->get();


        // ==========================================
        // 5. ANALISIS TREN PENGAJUAN PER TANGGAL
        // ==========================================

        $trenPengajuan = DB::table('fact_pengajuan')
            ->selectRaw('DATE(tanggal_pengajuan) as tanggal')
            ->selectRaw('SUM(jumlah_pengajuan) as total_pengajuan')
            ->groupByRaw('DATE(tanggal_pengajuan)')
            ->orderBy('tanggal')
            ->get();


        // ==========================================
        // 6. KIRIM DATA KE HALAMAN BLADE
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
     * Monitoring Pengaduan Masyarakat.
     */
    public function pengaduan(Request $request)
    {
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

        $kategori = Pengaduan::query()
            ->whereNotNull('kategori')
            ->where('kategori', '!=', '')
            ->distinct()
            ->orderBy('kategori')
            ->pluck('kategori');

        return view(
            'admin.monitoring.pengaduan',
            compact('pengaduan', 'kategori')
        );
    }
}
