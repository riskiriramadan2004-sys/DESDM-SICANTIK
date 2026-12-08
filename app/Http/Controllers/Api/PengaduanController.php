<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pengaduan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class PengaduanController extends Controller
{
    /**
     * Masyarakat mengirim pengaduan.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nama_lengkap' => ['required', 'string', 'max:255'],
            'nomor_hp' => ['required', 'string', 'max:20'],
            'kategori' => ['required', 'string', 'max:255'],
            'judul' => ['required', 'string', 'max:255'],
            'isi_pengaduan' => ['required', 'string'],
            'foto' => ['nullable', 'image', 'mimes:jpg,jpeg,png', 'max:2048'],
            'dokumen' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:5120'],
        ]);

        $fotoPath = null;
        $dokumenPath = null;

        try {
            if ($request->hasFile('foto')) {
                $fotoPath = $request->file('foto')
                    ->store('pengaduan/foto', 'public');
            }

            if ($request->hasFile('dokumen')) {
                $dokumenPath = $request->file('dokumen')
                    ->store('pengaduan/dokumen', 'public');
            }

            $pengaduan = Pengaduan::create([
                'nomor_pengaduan' => 'ADU-' . now()->format('Ymd') . '-' . Str::upper(Str::random(8)),
                'nama_lengkap' => $validated['nama_lengkap'],
                'nomor_hp' => $validated['nomor_hp'],
                'kategori' => $validated['kategori'],
                'judul' => $validated['judul'],
                'isi_pengaduan' => $validated['isi_pengaduan'],
                'foto' => $fotoPath,
                'dokumen' => $dokumenPath,
                'status' => 'Baru',
            ]);
        } catch (\Throwable $exception) {
            if ($fotoPath) {
                Storage::disk('public')->delete($fotoPath);
            }

            if ($dokumenPath) {
                Storage::disk('public')->delete($dokumenPath);
            }

            throw $exception;
        }

        return response()->json([
            'success' => true,
            'message' => 'Pengaduan berhasil dikirim.',
            'data' => $pengaduan,
        ], 201);
    }

    /**
     * Masyarakat mengecek status pengaduan.
     */
    public function checkStatus(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nomor_pengaduan' => ['required', 'string'],
            'nomor_hp' => ['required', 'string', 'max:20'],
        ]);

        $pengaduan = Pengaduan::where(
            'nomor_pengaduan',
            $validated['nomor_pengaduan']
        )->where(
            'nomor_hp',
            $validated['nomor_hp']
        )->first();

        if (!$pengaduan) {
            throw ValidationException::withMessages([
                'nomor_pengaduan' => [
                    'Nomor pengaduan atau nomor HP tidak sesuai.',
                ],
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status pengaduan berhasil ditemukan.',
            'data' => $pengaduan,
        ]);
    }

    /**
     * ADMIN: Menampilkan daftar pengaduan.
     */
    public function adminIndex(): JsonResponse
    {
        $pengaduans = Pengaduan::latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'message' => 'Daftar pengaduan berhasil ditemukan.',
            'data' => $pengaduans,
        ]);
    }

    /**
     * ADMIN: Menampilkan detail pengaduan.
     */
    public function adminShow(string $id): JsonResponse
    {
        $pengaduan = Pengaduan::findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Detail pengaduan berhasil ditemukan.',
            'data' => $pengaduan,
        ]);
    }

    /**
     * ADMIN: Memperbarui status dan tanggapan.
     */
    public function adminUpdate(Request $request, string $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'in:Baru,Diproses,Selesai'],
            'tanggapan' => ['nullable', 'string'],
        ]);

        $pengaduan = Pengaduan::findOrFail($id);

        $pengaduan->update([
            'status' => $validated['status'],
            'tanggapan' => $validated['tanggapan'] ?? null,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pengaduan berhasil diperbarui.',
            'data' => $pengaduan->fresh(),
        ]);
    }

    /**
     * ADMIN: Menghapus pengaduan.
     */
    public function adminDestroy(string $id): JsonResponse
    {
        $pengaduan = Pengaduan::findOrFail($id);

        // Menghapus foto jika tersedia.
        if ($pengaduan->foto) {
            Storage::disk('public')->delete($pengaduan->foto);
        }

        // Menghapus dokumen jika tersedia.
        if ($pengaduan->dokumen) {
            Storage::disk('public')->delete($pengaduan->dokumen);
        }

        // Menghapus data pengaduan.
        $pengaduan->delete();

        return response()->json([
            'success' => true,
            'message' => 'Pengaduan berhasil dihapus.',
        ]);
    }
}
