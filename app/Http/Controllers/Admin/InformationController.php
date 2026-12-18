<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Pegawai;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class InformationController extends Controller
{
    /**
     * Menampilkan daftar data kepegawaian dan Business Intelligence.
     */
    public function index(Request $request)
    {
        // =====================================================
        // 1. DATA KEPEGAWAIAN
        // =====================================================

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

        $pegawai = $query->paginate(10)->withQueryString();

        // =====================================================
        // 2. STATISTIK DATA OPERASIONAL
        // =====================================================

        $statistik = [
            'total' => Pegawai::count(),

            'aktif' => Pegawai::where('status_pegawai', 'aktif')->count(),

            'laki_laki' => Pegawai::where(
                'jenis_kelamin',
                'Laki-laki'
            )->count(),

            'perempuan' => Pegawai::where(
                'jenis_kelamin',
                'Perempuan'
            )->count(),

            'mendekati_pensiun' => Pegawai::whereNotNull('tanggal_pensiun')
                ->whereDate('tanggal_pensiun', '>=', now()->toDateString())
                ->whereDate('tanggal_pensiun', '<=', now()->addYears(5)->toDateString())
                ->count(),
        ];

        // =====================================================
        // 3. BUSINESS INTELLIGENCE - DATA MART KEPEGAWAIAN
        // =====================================================

        // Mengambil tanggal snapshot terbaru.
        $snapshot = DB::table('fact_kepegawaian')
            ->max('tanggal_snapshot');

        $baseQuery = DB::table('fact_kepegawaian')
            ->where('tanggal_snapshot', $snapshot);

        // Total pegawai berdasarkan Data Mart.
        $totalPegawai = (clone $baseQuery)
            ->sum('jumlah_pegawai');

        // =====================================================
        // 4. ANALISIS BERDASARKAN JENIS KELAMIN
        // =====================================================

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

        // =====================================================
        // 5. ANALISIS BERDASARKAN PENDIDIKAN
        // =====================================================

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

        // =====================================================
        // 6. ANALISIS BERDASARKAN STATUS PEGAWAI
        // =====================================================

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

        // =====================================================
        // 7. ANALISIS BERDASARKAN STATUS KEPEGAWAIAN
        // =====================================================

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

        // =====================================================
        // 8. ANALISIS BERDASARKAN UNIT KERJA
        // =====================================================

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

        // =====================================================
        // 9. ANALISIS RATA-RATA UMUR
        // =====================================================

        $rataRataUmur = (clone $baseQuery)
            ->whereNotNull('umur_tahun')
            ->avg('umur_tahun');

        // =====================================================
        // 10. ANALISIS RATA-RATA MASA KERJA
        // =====================================================

        $rataRataMasaKerja = (clone $baseQuery)
            ->whereNotNull('masa_kerja_tahun')
            ->avg('masa_kerja_tahun');

        // =====================================================
        // 11. ANALISIS KELOMPOK UMUR
        // =====================================================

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

        // =====================================================
        // 12. MENGIRIM DATA KE HALAMAN DATA KEPEGAWAIAN
        // =====================================================

        return view('admin.information.index', compact(
            'pegawai',
            'statistik',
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

    /**
     * Menampilkan formulir tambah pegawai.
     */
    public function create()
    {
        return view('admin.information.create');
    }

    /**
     * Menyimpan data pegawai baru.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'nip' => ['nullable', 'string', 'max:30', 'unique:pegawais,nip'],
            'nama' => ['required', 'string', 'max:150'],
            'jenis_kelamin' => ['nullable', Rule::in(['Laki-laki', 'Perempuan'])],
            'tempat_lahir' => ['nullable', 'string', 'max:100'],
            'tanggal_lahir' => ['nullable', 'date'],
            'pendidikan_terakhir' => ['nullable', 'string', 'max:100'],
            'status_kepegawaian' => ['required', 'string', 'max:100'],
            'status_pegawai' => ['required', Rule::in(['aktif', 'nonaktif', 'pensiun'])],
            'jabatan' => ['nullable', 'string', 'max:150'],
            'jenis_jabatan' => ['nullable', 'string', 'max:100'],
            'unit_kerja' => ['nullable', 'string', 'max:150'],
            'pangkat_golongan' => ['nullable', 'string', 'max:100'],
            'tanggal_mulai_kerja' => ['nullable', 'date'],
            'tanggal_mulai_jabatan' => ['nullable', 'date'],
            'batas_usia_pensiun' => ['nullable', 'integer', 'min:1', 'max:100'],
            'tanggal_pensiun' => ['nullable', 'date'],
            'keterangan' => ['nullable', 'string'],
        ], [
            'nip.unique' => 'NIP yang dimasukkan sudah terdaftar. Silakan gunakan NIP lain.',
            'nama.required' => 'Nama lengkap pegawai wajib diisi.',
            'status_kepegawaian.required' => 'Status kepegawaian wajib dipilih.',
            'status_pegawai.required' => 'Status pegawai wajib dipilih.',
        ]);

        Pegawai::create($validated);

        return redirect()
            ->route('admin.informasi.index')
            ->with('success', 'Data pegawai berhasil ditambahkan.');
    }

    /**
     * Menampilkan detail pegawai (read-only).
     */
    public function show(Pegawai $informasi)
    {
        return view('admin.information.show', [
            'pegawai' => $informasi,
        ]);
    }

    /**
     * Menampilkan formulir edit pegawai.
     */
    public function edit(Pegawai $informasi)
    {
        return view('admin.information.edit', [
            'pegawai' => $informasi,
        ]);
    }

    /**
     * Memperbarui data pegawai.
     */
    public function update(Request $request, Pegawai $informasi)
    {
        $validated = $request->validate([
            'nip' => [
                'nullable',
                'string',
                'max:30',
                Rule::unique('pegawais', 'nip')->ignore($informasi->id),
            ],
            'nama' => ['required', 'string', 'max:150'],
            'jenis_kelamin' => ['nullable', Rule::in(['Laki-laki', 'Perempuan'])],
            'tempat_lahir' => ['nullable', 'string', 'max:100'],
            'tanggal_lahir' => ['nullable', 'date'],
            'pendidikan_terakhir' => ['nullable', 'string', 'max:100'],
            'status_kepegawaian' => ['required', 'string', 'max:100'],
            'status_pegawai' => ['required', Rule::in(['aktif', 'nonaktif', 'pensiun'])],
            'jabatan' => ['nullable', 'string', 'max:150'],
            'jenis_jabatan' => ['nullable', 'string', 'max:100'],
            'unit_kerja' => ['nullable', 'string', 'max:150'],
            'pangkat_golongan' => ['nullable', 'string', 'max:100'],
            'tanggal_mulai_kerja' => ['nullable', 'date'],
            'tanggal_mulai_jabatan' => ['nullable', 'date'],
            'batas_usia_pensiun' => ['nullable', 'integer', 'min:1', 'max:100'],
            'tanggal_pensiun' => ['nullable', 'date'],
            'keterangan' => ['nullable', 'string'],
        ], [
            'nip.unique' => 'NIP tersebut sudah digunakan oleh pegawai lain. Silakan periksa kembali atau gunakan NIP lain.',
            'nama.required' => 'Nama lengkap pegawai wajib diisi.',
            'status_kepegawaian.required' => 'Status kepegawaian wajib dipilih.',
            'status_pegawai.required' => 'Status pegawai wajib dipilih.',
        ]);

        $informasi->update($validated);

        return redirect()
            ->route('admin.informasi.index')
            ->with('success', 'Data pegawai berhasil diperbarui.');
    }

    /**
     * Menghapus data pegawai.
     */
    public function destroy(Pegawai $informasi)
    {
        $informasi->delete();

        return redirect()
            ->route('admin.informasi.index')
            ->with('success', 'Data pegawai berhasil dihapus.');
    }

    /**
     * Mengimpor data pegawai dari CSV.
     */
    public function import(Request $request)
    {
        $request->validate([
            'file' => ['required', 'file', 'mimes:csv,txt', 'max:5120'],
        ]);

        $handle = fopen($request->file('file')->getRealPath(), 'r');

        if ($handle === false) {
            return back()->withErrors([
                'file' => 'File CSV tidak dapat dibaca.',
            ]);
        }

        $header = fgetcsv($handle, 0, ',');

        if (!$header) {
            fclose($handle);

            return back()->withErrors([
                'file' => 'File CSV kosong atau tidak valid.',
            ]);
        }

        $header[0] = preg_replace('/^\xEF\xBB\xBF/', '', $header[0]);

        $header = array_map(
            fn ($column) => strtolower(trim($column)),
            $header
        );

        $kolomDiizinkan = [
            'nip',
            'nama',
            'jenis_kelamin',
            'tempat_lahir',
            'tanggal_lahir',
            'pendidikan_terakhir',
            'status_kepegawaian',
            'status_pegawai',
            'jabatan',
            'jenis_jabatan',
            'unit_kerja',
            'pangkat_golongan',
            'tanggal_mulai_kerja',
            'tanggal_mulai_jabatan',
            'batas_usia_pensiun',
            'tanggal_pensiun',
            'keterangan',
        ];

        if (
            count($header) !== count(array_unique($header)) ||
            array_diff(['nama', 'status_kepegawaian'], $header) ||
            array_diff($header, $kolomDiizinkan)
        ) {
            fclose($handle);

            return back()->withErrors([
                'file' => 'Header CSV tidak valid. Gunakan nama kolom tabel pegawais, termasuk nama dan status_kepegawaian.',
            ]);
        }

        $jumlah = 0;

        while (($data = fgetcsv($handle, 0, ',')) !== false) {
            if (count($data) !== count($header)) {
                continue;
            }

            $row = array_combine($header, $data);

            $row = array_map(
                fn ($value) => is_string($value) ? trim($value) : $value,
                $row
            );

            if (empty($row['nama']) || empty($row['status_kepegawaian'])) {
                continue;
            }

            if (empty($row['status_pegawai'])) {
                $row['status_pegawai'] = 'aktif';
            }

            if (!in_array($row['status_pegawai'], ['aktif', 'nonaktif', 'pensiun'], true)) {
                continue;
            }

            if (
                !empty($row['jenis_kelamin']) &&
                !in_array($row['jenis_kelamin'], ['Laki-laki', 'Perempuan'], true)
            ) {
                continue;
            }

            try {
                if (!empty($row['nip'])) {
                    Pegawai::updateOrCreate(
                        ['nip' => $row['nip']],
                        $row
                    );
                } else {
                    Pegawai::create($row);
                }

                $jumlah++;
            } catch (\Throwable $e) {
                continue;
            }
        }

        fclose($handle);

        return redirect()
            ->route('admin.informasi.index')
            ->with('success', "{$jumlah} baris data pegawai berhasil diproses.");
    }
}
