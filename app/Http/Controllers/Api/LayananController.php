<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Layanan;
use App\Models\BidangLayanan;
use App\Models\PengajuanLayanan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class LayananController extends Controller
{
    /**
     * PUBLIK: Menampilkan daftar layanan aktif.
     */
    public function index(): JsonResponse
    {
        $layanan = Layanan::with('bidangLayanan')
            ->where('status', true)
            ->orderBy('nama')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar layanan berhasil diambil.',
            'data' => $layanan,
        ]);
    }

    /**
     * PUBLIK: Menampilkan detail layanan.
     */
    public function show(string $id): JsonResponse
{
    $layanan = Layanan::with('bidangLayanan')
        ->where('status', true)
        ->findOrFail($id);

    return response()->json([
        'success' => true,
        'message' => 'Detail layanan berhasil diambil.',
        'data' => $layanan,
    ]);
}

    public function masterIndex(): JsonResponse
{
    $layanans = Layanan::with('bidangLayanan')
        ->orderBy('created_at', 'desc')
        ->paginate(10);

    return response()->json([
        'success' => true,
        'message' => 'Data master layanan berhasil diambil.',
        'data' => $layanans,
    ]);
}
public function bidangIndex(): JsonResponse
{
    $bidangLayanans = BidangLayanan::where('status', true)
        ->orderBy('nama', 'asc')
        ->get();

    return response()->json([
        'success' => true,
        'message' => 'Data bidang layanan berhasil diambil.',
        'data' => $bidangLayanans,
    ]);
}
public function masterStore(Request $request): JsonResponse
{
    $validated = $request->validate([
        'bidang_layanan_id' => 'required|exists:bidang_layanans,id',
        'nomor_layanan' => 'required|string|max:255|unique:layanans,nomor_layanan',
        'nama' => 'required|string|max:255',
        'deskripsi' => 'nullable|string',
        'status' => 'sometimes|boolean',
    ]);

    $validated['status'] = $validated['status'] ?? true;

    $layanan = Layanan::create($validated);

    return response()->json([
        'success' => true,
        'message' => 'Layanan berhasil ditambahkan.',
        'data' => $layanan->load('bidangLayanan'),
    ], 201);
}
public function masterShow(string $id): JsonResponse
{
    $layanan = Layanan::with('bidangLayanan')
        ->findOrFail($id);

    return response()->json([
        'success' => true,
        'message' => 'Detail master layanan berhasil diambil.',
        'data' => $layanan,
    ]);
}

public function masterUpdate(Request $request, string $id): JsonResponse
{
    $layanan = Layanan::findOrFail($id);

    $validated = $request->validate([
        'bidang_layanan_id' => 'required|exists:bidang_layanans,id',
        'nomor_layanan' => 'required|string|max:255|unique:layanans,nomor_layanan,' . $id,
        'nama' => 'required|string|max:255',
        'deskripsi' => 'nullable|string',
        'status' => 'required|boolean',
    ]);

    $layanan->update($validated);

    return response()->json([
        'success' => true,
        'message' => 'Layanan berhasil diperbarui.',
        'data' => $layanan->fresh()->load('bidangLayanan'),
    ]);
}
public function masterDestroy(string $id): JsonResponse
{
    $layanan = Layanan::findOrFail($id);

    if ($layanan->pengajuanLayanans()->exists()) {
        return response()->json([
            'success' => false,
            'message' => 'Layanan tidak dapat dihapus karena sudah memiliki riwayat pengajuan. Silakan nonaktifkan layanan.',
        ], 422);
    }

    $layanan->delete();

    return response()->json([
        'success' => true,
        'message' => 'Layanan berhasil dihapus.',
    ]);
}

    /**
     * PUBLIK: Mengirim pengajuan layanan.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'layanan_id' => [
                'required',
                'integer',
                Rule::exists('layanans', 'id')
                    ->where('status', true),
            ],
            'jenis_pemohon' => [
                'required',
                Rule::in(['perorangan', 'instansi']),
            ],
            'nama_lengkap' => [
                'required',
                'string',
                'max:255',
            ],
            'nama_instansi' => [
                'nullable',
                'required_if:jenis_pemohon,instansi',
                'string',
                'max:255',
            ],
            'nomor_hp' => [
                'required',
                'string',
                'max:20',
            ],
            'alamat' => [
                'required',
                'string',
            ],
            'keperluan' => [
                'required',
                'string',
            ],
        ]);

        $pengajuan = DB::transaction(function () use ($validated) {
            $nomorPengajuan = 'LO-' .
                now()->format('Ymd') .
                '-' .
                strtoupper(Str::random(5));

            return PengajuanLayanan::create([
                ...$validated,
                'nomor_pengajuan' => $nomorPengajuan,
                'status' => 'Menunggu Verifikasi',
            ]);
        });

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan layanan berhasil dikirim.',
            'data' => [
                'nomor_pengajuan' => $pengajuan->nomor_pengajuan,
                'nama_lengkap' => $pengajuan->nama_lengkap,
                'jenis_pemohon' => $pengajuan->jenis_pemohon,
                'status' => $pengajuan->status,
                'created_at' => $pengajuan->created_at,
            ],
        ], 201);
    }

    /**
     * ADMIN: Menampilkan daftar pengajuan layanan.
     */
    public function adminIndex(): JsonResponse
    {
        $pengajuans = PengajuanLayanan::with('layanan.bidangLayanan')
            ->latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'message' => 'Daftar pengajuan layanan berhasil ditemukan.',
            'data' => $pengajuans,
        ]);
    }

    /**
     * ADMIN: Menampilkan detail pengajuan layanan.
     */
    public function adminShow(string $id): JsonResponse
    {
        $pengajuan = PengajuanLayanan::with('layanan.bidangLayanan')
            ->findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Detail pengajuan layanan berhasil ditemukan.',
            'data' => $pengajuan,
        ]);
    }

    /**
     * ADMIN: Memperbarui status dan catatan petugas.
     */
    public function adminUpdate(Request $request, string $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => [
                'required',
                'in:Menunggu Verifikasi,Diverifikasi,Disetujui,Ditolak',
            ],
            'keterangan' => [
                'nullable',
                'string',
                'max:1000',
            ],
        ]);

        $pengajuan = DB::transaction(function () use ($validated, $id) {
            $pengajuan = PengajuanLayanan::findOrFail($id);

            $pengajuan->update([
                'status' => $validated['status'],
                'catatan_petugas' => $validated['keterangan'] ?? null,
            ]);

            return $pengajuan->fresh()->load('layanan.bidangLayanan');
        });

        return response()->json([
            'success' => true,
            'message' => 'Status pengajuan layanan berhasil diperbarui.',
            'data' => $pengajuan,
        ]);
    }
}
