<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PengajuanBantuan;
use App\Models\PengajuanLayanan;
use App\Models\Pengaduan;
use App\Models\Layanan;
use Illuminate\Http\Request;

class MonitoringApiController extends Controller
{
    // MONITORING PENGAJUAN BANTUAN
    public function bantuan(Request $request)
    {
        $query = PengajuanBantuan::with('riwayat');

        if ($request->filled('nomor_pengajuan')) {
            $query->where('nomor_pengajuan', 'like', '%' . $request->nomor_pengajuan . '%');
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate('created_at', '>=', $request->tanggal_mulai);
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate('created_at', '<=', $request->tanggal_akhir);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data monitoring pengajuan bantuan berhasil diambil.',
            'data' => $query->latest()->paginate(10),
        ]);
    }

    // DETAIL MONITORING PENGAJUAN BANTUAN
    public function bantuanDetail($id)
    {
        $data = PengajuanBantuan::with('riwayat')->find($id);

        if (!$data) {
            return response()->json([
                'success' => false,
                'message' => 'Data pengajuan bantuan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail pengajuan bantuan berhasil diambil.',
            'data' => $data,
        ]);
    }

    // MONITORING PENGAJUAN LAYANAN
    public function layanan(Request $request)
    {
        $query = PengajuanLayanan::with('layanan');

        if ($request->filled('nomor_pengajuan')) {
            $query->where('nomor_pengajuan', 'like', '%' . $request->nomor_pengajuan . '%');
        }

        if ($request->filled('layanan_id')) {
            $query->where('layanan_id', $request->layanan_id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate('created_at', '>=', $request->tanggal_mulai);
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate('created_at', '<=', $request->tanggal_akhir);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data monitoring pengajuan layanan berhasil diambil.',
            'data' => $query->latest()->paginate(10),
            'daftar_layanan' => Layanan::orderBy('nama')->get(),
        ]);
    }

    // MONITORING PENGADUAN
    public function pengaduan(Request $request)
    {
        $query = Pengaduan::query();

        if ($request->filled('nomor_pengaduan')) {
            $query->where('nomor_pengaduan', 'like', '%' . $request->nomor_pengaduan . '%');
        }

        if ($request->filled('kategori')) {
            $query->where('kategori', $request->kategori);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('tanggal_mulai')) {
            $query->whereDate('created_at', '>=', $request->tanggal_mulai);
        }

        if ($request->filled('tanggal_akhir')) {
            $query->whereDate('created_at', '<=', $request->tanggal_akhir);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data monitoring pengaduan berhasil diambil.',
            'data' => $query->latest()->paginate(10),
        ]);
    }
}