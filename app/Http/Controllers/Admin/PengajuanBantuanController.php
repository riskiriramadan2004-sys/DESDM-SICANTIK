<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\PengajuanBantuan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class PengajuanBantuanController extends Controller
{
    /**
     * Menampilkan daftar pengajuan bantuan.
     */
    public function index()
    {
        $pengajuan = PengajuanBantuan::latest()->paginate(10);

        return view(
            'admin.pengajuan-bantuan.index',
            compact('pengajuan')
        );
    }

    /**
     * Menampilkan detail pengajuan.
     */
    public function show(PengajuanBantuan $pengajuanBantuan)
    {
        $pengajuanBantuan->load('riwayat');

        return view(
            'admin.pengajuan-bantuan.show',
            compact('pengajuanBantuan')
        );
    }

    /**
     * Menampilkan dokumen pengajuan.
     */
    public function dokumen(
        PengajuanBantuan $pengajuanBantuan,
        string $jenis
    ) {
        $dokumen = match ($jenis) {
            'ktp' => $pengajuanBantuan->dokumen_ktp,
            'kk' => $pengajuanBantuan->dokumen_kk,
            'pendukung' => $pengajuanBantuan->dokumen_pendukung,
            default => null,
        };

        if (!$dokumen) {
            abort(404, 'Dokumen tidak ditemukan.');
        }

        if (!Storage::disk('public')->exists($dokumen)) {
            abort(404, 'File dokumen tidak ditemukan.');
        }

        return Storage::disk('public')->response($dokumen);
    }

    /**
     * Memperbarui status dan mencatat riwayat pengajuan.
     */
    public function verifikasi(
        Request $request,
        PengajuanBantuan $pengajuanBantuan
    ) {
        $validated = $request->validate([
            'status' => [
                'required',
                'in:Diverifikasi,Disetujui,Ditolak',
            ],

            'keterangan' => [
                'nullable',
                'string',
                'max:1000',
            ],
        ]);

        DB::transaction(function () use (
            $validated,
            $pengajuanBantuan
        ) {
            // Perbarui status pengajuan.
            $pengajuanBantuan->update([
                'status' => $validated['status'],
                'catatan_petugas' => $validated['keterangan'] ?? null,
            ]);

            // Catat perubahan status ke riwayat.
            $pengajuanBantuan->riwayat()->create([
                'status' => $validated['status'],
                'keterangan' => $validated['keterangan'] ?? null,
            ]);
        });

        return redirect()
            ->route(
                'admin.pengajuan-bantuan.show',
                $pengajuanBantuan
            )
            ->with(
                'success',
                'Status pengajuan berhasil diperbarui.'
            );
    }
}
