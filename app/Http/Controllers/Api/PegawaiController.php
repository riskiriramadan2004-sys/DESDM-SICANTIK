<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pegawai;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\Rule;

class PegawaiController extends Controller
{
    // ==========================================
    // DAFTAR PEGAWAI
    // ==========================================

    public function index(Request $request): JsonResponse
    {
        $query = Pegawai::query()->orderBy('nama');

        if ($request->filled('cari')) {
            $cari = $request->cari;

            $query->where(function ($q) use ($cari) {
                $q->where('nama', 'like', "%{$cari}%")
                    ->orWhere('nip', 'like', "%{$cari}%")
                    ->orWhere('jabatan', 'like', "%{$cari}%")
                    ->orWhere('unit_kerja', 'like', "%{$cari}%");
            });
        }

        if ($request->filled('jenis_kelamin')) {
            $query->where('jenis_kelamin', $request->jenis_kelamin);
        }

        if ($request->filled('status_pegawai')) {
            $query->where('status_pegawai', $request->status_pegawai);
        }

        if ($request->filled('status_kepegawaian')) {
            $query->where('status_kepegawaian', $request->status_kepegawaian);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data pegawai berhasil diambil.',
            'data' => $query->paginate(10)->withQueryString(),
        ]);
    }

    // ==========================================
    // DETAIL PEGAWAI
    // ==========================================

    public function show(int $id): JsonResponse
    {
        $pegawai = Pegawai::findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => 'Detail pegawai berhasil diambil.',
            'data' => $pegawai,
        ]);
    }

    // ==========================================
    // TAMBAH PEGAWAI
    // ==========================================

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'nip' => [
                'nullable',
                'string',
                'max:30',
                'unique:pegawais,nip',
            ],
            'nama' => ['required', 'string', 'max:150'],
            'jenis_kelamin' => [
                'required',
                Rule::in(['Laki-laki', 'Perempuan']),
            ],
            'tempat_lahir' => ['nullable', 'string', 'max:100'],
            'tanggal_lahir' => ['nullable', 'date'],
            'pendidikan_terakhir' => ['nullable', 'string', 'max:100'],
            'status_kepegawaian' => ['required', 'string', 'max:50'],
            'status_pegawai' => [
                'required',
                Rule::in(['aktif', 'nonaktif', 'pensiun']),
            ],
            'jabatan' => ['nullable', 'string', 'max:150'],
            'jenis_jabatan' => ['nullable', 'string', 'max:50'],
            'unit_kerja' => ['nullable', 'string', 'max:150'],
            'pangkat_golongan' => ['nullable', 'string', 'max:50'],
            'tanggal_mulai_kerja' => ['nullable', 'date'],
            'tanggal_mulai_jabatan' => ['nullable', 'date'],
            'batas_usia_pensiun' => ['nullable', 'integer', 'min:1', 'max:100'],
            'tanggal_pensiun' => ['nullable', 'date'],
            'keterangan' => ['nullable', 'string'],
        ]);

        $pegawai = Pegawai::create($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data pegawai berhasil ditambahkan.',
            'data' => $pegawai,
        ], 201);
    }

    // ==========================================
    // EDIT PEGAWAI
    // ==========================================

    public function update(Request $request, int $id): JsonResponse
    {
        $pegawai = Pegawai::findOrFail($id);

        $validated = $request->validate([
            'nip' => [
                'sometimes',
                'nullable',
                'string',
                'max:30',
                Rule::unique('pegawais', 'nip')->ignore($pegawai->id),
            ],
            'nama' => ['sometimes', 'required', 'string', 'max:150'],
            'jenis_kelamin' => [
                'sometimes',
                'required',
                Rule::in(['Laki-laki', 'Perempuan']),
            ],
            'tempat_lahir' => ['sometimes', 'nullable', 'string', 'max:100'],
            'tanggal_lahir' => ['sometimes', 'nullable', 'date'],
            'pendidikan_terakhir' => ['sometimes', 'nullable', 'string', 'max:100'],
            'status_kepegawaian' => ['sometimes', 'required', 'string', 'max:50'],
            'status_pegawai' => [
                'sometimes',
                'required',
                Rule::in(['aktif', 'nonaktif', 'pensiun']),
            ],
            'jabatan' => ['sometimes', 'nullable', 'string', 'max:150'],
            'jenis_jabatan' => ['sometimes', 'nullable', 'string', 'max:50'],
            'unit_kerja' => ['sometimes', 'nullable', 'string', 'max:150'],
            'pangkat_golongan' => ['sometimes', 'nullable', 'string', 'max:50'],
            'tanggal_mulai_kerja' => ['sometimes', 'nullable', 'date'],
            'tanggal_mulai_jabatan' => ['sometimes', 'nullable', 'date'],
            'batas_usia_pensiun' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:100'],
            'tanggal_pensiun' => ['sometimes', 'nullable', 'date'],
            'keterangan' => ['sometimes', 'nullable', 'string'],
        ]);

        $pegawai->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data pegawai berhasil diperbarui.',
            'data' => $pegawai->fresh(),
        ]);
    }

    // ==========================================
    // HAPUS PEGAWAI
    // ==========================================

    public function destroy(int $id): JsonResponse
    {
        $pegawai = Pegawai::findOrFail($id);

        $pegawai->delete();

        return response()->json([
            'success' => true,
            'message' => 'Data pegawai berhasil dihapus.',
        ]);
    }
}
