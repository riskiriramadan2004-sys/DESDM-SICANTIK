<?php

namespace App\Http\Controllers;

use App\Models\PengajuanBantuan;
use App\Models\PengajuanLayanan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class PengajuanBantuanController extends Controller
{
    /**
     * Menampilkan form pengajuan bantuan.
     */
    public function create()
    {
        return view('pengajuan-bantuan.create');
    }

    /**
     * Menyimpan pengajuan bantuan.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'nik' => 'required|string|size:16',
            'nama_lengkap' => 'required|string|max:255',
            'nomor_kk' => 'required|string|size:16',
            'nomor_hp' => 'required|string|max:20',
            'alamat' => 'required|string',
            'desa_kelurahan' => 'required|string|max:255',
            'kecamatan' => 'required|string|max:255',
            'kabupaten_kota' => 'required|string|max:255',
            'provinsi' => 'required|string|max:255',

            'status_kepemilikan_rumah' => 'required|string|max:255',
            'kondisi_rumah' => 'required|string|max:255',
            'sumber_listrik' => 'required|string|max:255',
            'daya_listrik' => 'required|string|max:255',

            'alasan_pengajuan' => 'required|string',

            'dokumen_ktp' => 'required|file|mimes:pdf,jpg,jpeg,png|max:2048',
            'dokumen_kk' => 'required|file|mimes:pdf,jpg,jpeg,png|max:2048',
            'dokumen_pendukung' => 'nullable|file|mimes:pdf,jpg,jpeg,png|max:2048',
        ]);

        $uploadedFiles = [];

        try {
            $pengajuan = DB::transaction(function () use (
                $request,
                $validated,
                &$uploadedFiles
            ) {
                // Upload dokumen pengajuan.
                foreach ([
                    'dokumen_ktp',
                    'dokumen_kk',
                    'dokumen_pendukung',
                ] as $field) {
                    if ($request->hasFile($field)) {
                        $path = $request->file($field)
                            ->store('dokumen-pengajuan', 'public');

                        $validated[$field] = $path;
                        $uploadedFiles[] = $path;
                    }
                }

                // Status awal pengajuan.
                $validated['status'] = 'Menunggu Verifikasi';

                // Simpan data pengajuan.
                $pengajuan = PengajuanBantuan::create($validated);

                // Simpan riwayat awal pengajuan.
                $pengajuan->riwayat()->create([
                    'status' => $pengajuan->status,
                    'keterangan' => 'Pengajuan bantuan berhasil dikirim.',
                ]);

                return $pengajuan;
            });

            return view(
                'pengajuan-bantuan.berhasil',
                compact('pengajuan')
            );

        } catch (\Throwable $e) {
            // Hapus file jika penyimpanan database gagal.
            foreach ($uploadedFiles as $path) {
                Storage::disk('public')->delete($path);
            }

            throw $e;
        }
    }

    /**
     * Menampilkan halaman cek status.
     */
    public function cekStatus()
    {
        return view('pengajuan-bantuan.cek-status');
    }

    /**
     * Menampilkan hasil cek status.
     *
     * Dapat digunakan untuk:
     * - Bantuan Listrik
     * - Layanan Online
     */
    public function hasilStatus(Request $request)
    {
        $request->validate([
            'nomor_pengajuan' => 'required|string',
        ]);

        $nomorPengajuan = trim($request->nomor_pengajuan);

        // Pengecekan pengajuan layanan online.
        if (str_starts_with(strtoupper($nomorPengajuan), 'LO-')) {

            $pengajuanLayanan = PengajuanLayanan::with(
                'layanan.bidangLayanan'
            )->where(
                'nomor_pengajuan',
                $nomorPengajuan
            )->first();

            return view(
                'pengajuan-bantuan.hasil-status',
                compact('pengajuanLayanan')
            );
        }

        // Pengecekan pengajuan bantuan listrik.
        $pengajuan = PengajuanBantuan::where(
            'nomor_pengajuan',
            $nomorPengajuan
        )->first();

        // Ambil riwayat terbaru.
        $riwayatTerbaru = null;

        if ($pengajuan) {
            $riwayatTerbaru = $pengajuan
                ->riwayat()
                ->latest('created_at')
                ->first();
        }

        return view(
            'pengajuan-bantuan.hasil-status',
            compact(
                'pengajuan',
                'riwayatTerbaru'
            )
        );
    }
}
