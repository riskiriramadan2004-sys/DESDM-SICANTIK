<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Carbon\Carbon;

class UserController extends Controller
{
    /**
     * Pastikan hanya Super Admin yang dapat mengakses
     * manajemen user.
     */
    private function authorizeSuperAdmin(): void
    {
        abort_unless(
            auth()->check() &&
            auth()->user()->role === 'super_admin',
            403,
            'Anda tidak memiliki izin untuk mengakses manajemen user.'
        );
    }

    /**
     * Menampilkan daftar user/admin beserta statistik BI.
     */
    public function index()
    {
        $this->authorizeSuperAdmin();

        // Data tabel manajemen user
        $users = User::latest()->paginate(10);

        // Total seluruh akun administrator
        $totalAdministrator = User::count();

        // Total admin bidang (tanpa Super Admin)
        $totalAdminBidang = User::whereIn('role', [
            'admin_layanan',
            'admin_informasi',
            'admin_pengaduan',
            'admin_bantuan',
        ])->count();

        // Total akun Super Admin
        $totalSuperAdmin = User::where(
            'role',
            'super_admin'
        )->count();

        // Jumlah akun yang dibuat pada bulan berjalan
        $awalBulan = Carbon::now()->startOfMonth();
        $akhirBulan = Carbon::now()->endOfMonth();

        $akunBulanIni = User::whereBetween('created_at', [
            $awalBulan,
            $akhirBulan,
        ])->count();

        /*
         * DISTRIBUSI ADMIN BIDANG
         * Super Admin sengaja tidak dimasukkan ke grafik.
         */
        $roleLabels = [
            'Admin Layanan',
            'Admin Informasi',
            'Admin Pengaduan',
            'Admin Bantuan',
        ];

        $roleData = [
            User::where('role', 'admin_layanan')->count(),
            User::where('role', 'admin_informasi')->count(),
            User::where('role', 'admin_pengaduan')->count(),
            User::where('role', 'admin_bantuan')->count(),
        ];

        /*
         * TREN PENAMBAHAN AKUN 6 BULAN TERAKHIR
         */
        $bulanLabels = [];
        $bulanData = [];

        $awalPeriode = Carbon::now()
            ->copy()
            ->startOfMonth()
            ->subMonths(5);

        for ($i = 0; $i < 6; $i++) {
            $tanggalMulai = $awalPeriode
                ->copy()
                ->addMonths($i)
                ->startOfMonth();

            $tanggalAkhir = $tanggalMulai
                ->copy()
                ->endOfMonth();

            $bulanLabels[] = $tanggalMulai->translatedFormat('M Y');

            $bulanData[] = User::whereBetween('created_at', [
                $tanggalMulai,
                $tanggalAkhir,
            ])->count();
        }

        return view('admin.users.index', compact(
            'users',
            'totalAdministrator',
            'totalAdminBidang',
            'totalSuperAdmin',
            'akunBulanIni',
            'roleLabels',
            'roleData',
            'bulanLabels',
            'bulanData'
        ));
    }

    /**
     * Menampilkan form tambah user.
     */
    public function create()
    {
        $this->authorizeSuperAdmin();

        return view('admin.users.create');
    }

    /**
     * Menyimpan user baru.
     */
    public function store(Request $request)
    {
        $this->authorizeSuperAdmin();

        $validated = $request->validate([
            'name' => [
                'required',
                'string',
                'max:255',
            ],

            'email' => [
                'required',
                'email',
                'max:255',
                'unique:users,email',
            ],

            'password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
            ],

            'role' => [
                'required',
                'in:super_admin,admin_informasi,admin_pengaduan,admin_bantuan,admin_layanan',
            ],
        ]);

        User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => $validated['password'],
            'role' => $validated['role'],
        ]);

        return redirect()
            ->route('admin.users.index')
            ->with('success', 'User berhasil ditambahkan.');
    }

    /**
     * Menampilkan form edit user.
     */
    public function edit(User $user)
    {
        $this->authorizeSuperAdmin();

        return view('admin.users.edit', compact('user'));
    }

    /**
     * Memperbarui user.
     */
    public function update(Request $request, User $user)
    {
        $this->authorizeSuperAdmin();

        $validated = $request->validate([
            'name' => [
                'required',
                'string',
                'max:255',
            ],

            'email' => [
                'required',
                'email',
                'max:255',
                'unique:users,email,' . $user->id,
            ],

            'role' => [
                'required',
                'in:super_admin,admin_informasi,admin_pengaduan,admin_bantuan,admin_layanan',
            ],

            'password' => [
                'nullable',
                'string',
                'min:8',
                'confirmed',
            ],
        ]);

        $user->name = $validated['name'];
        $user->email = $validated['email'];
        $user->role = $validated['role'];

        /*
         * Password hanya diubah jika diisi.
         * Model User menggunakan cast hashed.
         */
        if (!empty($validated['password'])) {
            $user->password = $validated['password'];
        }

        $user->save();

        return redirect()
            ->route('admin.users.index')
            ->with('success', 'Data user berhasil diperbarui.');
    }

    /**
     * Menghapus user.
     */
    public function destroy(User $user)
    {
        $this->authorizeSuperAdmin();

        // Tidak boleh menghapus akun yang sedang digunakan
        if (auth()->id() === $user->id) {
            return back()->withErrors([
                'user' => 'Akun yang sedang digunakan tidak dapat dihapus.',
            ]);
        }

        // Tidak boleh menghapus Super Admin terakhir
        if ($user->role === 'super_admin') {
            $jumlahSuperAdmin = User::where(
                'role',
                'super_admin'
            )->count();

            if ($jumlahSuperAdmin <= 1) {
                return back()->withErrors([
                    'user' => 'Super Admin terakhir tidak dapat dihapus.',
                ]);
            }
        }

        $user->delete();

        return redirect()
            ->route('admin.users.index')
            ->with('success', 'User berhasil dihapus.');
    }
}
