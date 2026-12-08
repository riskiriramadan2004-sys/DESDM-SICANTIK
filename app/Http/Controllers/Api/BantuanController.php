<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PengajuanBantuan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

class BantuanController extends Controller
{
    /**
     * Mengirim pengajuan bantuan dari masyarakat.
     */
    public function store(Request $request): JsonResponse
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

                $validated['status'] = 'Menunggu Verifikasi';

                $pengajuan = PengajuanBantuan::create($validated);

                $pengajuan->riwayat()->create([
                    'status' => $pengajuan->status,
                    'keterangan' => 'Pengajuan bantuan berhasil dikirim.',
                ]);

                return $pengajuan;
            });

            return response()->json([
                'success' => true,
                'message' => 'Pengajuan bantuan berhasil dikirim.',
                'data' => [
                    'nomor_pengajuan' => $pengajuan->nomor_pengajuan,
                    'nama_lengkap' => $pengajuan->nama_lengkap,
                    'status' => $pengajuan->status,
                    'created_at' => $pengajuan->created_at,
                ],
            ], 201);

        } catch (\Throwable $e) {
            foreach ($uploadedFiles as $path) {
                Storage::disk('public')->delete($path);
            }

            throw $e;
        }
    }

    /**
     * Masyarakat mengecek status dan riwayat pengajuan bantuan.
     */
    public function checkStatus(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nomor_pengajuan' => 'required|string|max:255',
            'nik' => 'required|string|size:16',
        ]);

        $pengajuan = PengajuanBantuan::with([
            'riwayat' => function ($query) {
                $query->orderBy('created_at', 'asc');
            },
        ])
            ->where('nomor_pengajuan', $validated['nomor_pengajuan'])
            ->where('nik', $validated['nik'])
            ->first();

        if (!$pengajuan) {
            throw ValidationException::withMessages([
                'nomor_pengajuan' => [
                    'Nomor pengajuan atau NIK tidak sesuai.',
                ],
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status pengajuan berhasil ditemukan.',
            'data' => [
                'nomor_pengajuan' => $pengajuan->nomor_pengajuan,
                'nama_lengkap' => $pengajuan->nama_lengkap,
                'status' => $pengajuan->status,
                'catatan_petugas' => $pengajuan->catatan_petugas,
                'created_at' => $pengajuan->created_at,
                'riwayat' => $pengajuan->riwayat,
            ],
        ]);
    }

    /**
     * ADMIN: Menampilkan daftar pengajuan bantuan.
     */
    public function adminIndex(): JsonResponse
    {
        $pengajuans = PengajuanBantuan::latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'message' => 'Daftar pengajuan bantuan berhasil ditemukan.',
            'data' => $pengajuans,
        ]);
    }

    /**
     * ADMIN: Menampilkan detail pengajuan dan riwayatnya.
     */
    public function adminShow(string $id): JsonResponse
    {
        $pengajuan = PengajuanBantuan::with([
            'riwayat' => function ($query) {
                $query->orderBy('created_at', 'asc');
            },
        ])->findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Detail pengajuan bantuan berhasil ditemukan.',
            'data' => $pengajuan,
        ]);
    }

    /**
     * ADMIN: Preview dokumen pengajuan bantuan secara langsung.
     */
    public function adminPreviewDocument(string $id, string $jenis)
    {
        $pengajuan = PengajuanBantuan::findOrFail($id);

        // Menentukan kolom dokumen berdasarkan jenis.
        $field = match ($jenis) {
            'ktp' => 'dokumen_ktp',
            'kk' => 'dokumen_kk',
            'pendukung' => 'dokumen_pendukung',
            default => abort(404, 'Jenis dokumen tidak ditemukan.'),
        };

        $path = $pengajuan->{$field};

        // Memastikan dokumen tersedia.
        if (!$path || !Storage::disk('public')->exists($path)) {
            abort(404, 'Dokumen tidak ditemukan.');
        }

        // Mendapatkan lokasi file.
        $filePath = Storage::disk('public')->path($path);

        // Memeriksa tipe file menggunakan fungsi PHP.
        $mimeType = mime_content_type($filePath);

        $allowedMimeTypes = [
            'application/pdf',
            'image/jpeg',
            'image/png',
        ];

        if (
            $mimeType === false ||
            !in_array($mimeType, $allowedMimeTypes, true)
        ) {
            abort(415, 'Format dokumen tidak didukung.');
        }

        $extension = strtolower(pathinfo($path, PATHINFO_EXTENSION));

        $filename = "dokumen-{$jenis}.{$extension}";

        // Mengirim file agar ditampilkan langsung, bukan diunduh.
        return response()->file($filePath, [
            'Content-Type' => $mimeType,
            'Content-Disposition' => 'inline; filename="' . $filename . '"',
            'X-Content-Type-Options' => 'nosniff',
            'Cache-Control' => 'private, no-store',
        ]);
    }

    /**
     * ADMIN: Memperbarui status dan catatan petugas.
     */
    public function adminUpdate(Request $request, string $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => 'required|in:Diverifikasi,Disetujui,Ditolak',
            'catatan_petugas' => 'nullable|string',
        ]);

        $pengajuan = DB::transaction(function () use ($validated, $id) {
            $pengajuan = PengajuanBantuan::findOrFail($id);

            $pengajuan->update([
                'status' => $validated['status'],
                'catatan_petugas' => $validated['catatan_petugas'] ?? null,
            ]);

            $pengajuan->riwayat()->create([
                'status' => $validated['status'],
                'keterangan' => $validated['catatan_petugas']
                    ?? 'Status pengajuan diperbarui oleh petugas.',
            ]);

            return $pengajuan->fresh()->load('riwayat');
        });

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan bantuan berhasil diperbarui.',
            'data' => $pengajuan,
        ]);
    }

    /**
     * ADMIN: Menghapus pengajuan bantuan beserta riwayat dan dokumennya.
     */
    public function adminDestroy(string $id): JsonResponse
    {
        $pengajuan = PengajuanBantuan::findOrFail($id);

        // Simpan lokasi dokumen sebelum data dihapus.
        $dokumen = array_unique(array_filter([
            $pengajuan->dokumen_ktp,
            $pengajuan->dokumen_kk,
            $pengajuan->dokumen_pendukung,
        ]));

        // Hapus riwayat dan data pengajuan dalam satu transaksi.
        DB::transaction(function () use ($pengajuan) {
            $pengajuan->riwayat()->delete();

            $pengajuan->delete();
        });

        // Hapus dokumen setelah transaksi database berhasil.
        foreach ($dokumen as $file) {
            Storage::disk('public')->delete($file);
        }

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan bantuan berhasil dihapus.',
        ]);
    }
}
