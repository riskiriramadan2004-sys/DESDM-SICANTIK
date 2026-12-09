
<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\InformationController;
use App\Http\Controllers\Api\PegawaiController;
use App\Http\Controllers\Api\PengaduanController;
use App\Http\Controllers\Api\BantuanController;
use App\Http\Controllers\Api\LayananController;
use App\Http\Controllers\Api\MonitoringApiController;

// ==========================================
// AUTENTIKASI ADMIN
// ==========================================

Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', [AuthController::class, 'user']);
    Route::post('/logout', [AuthController::class, 'logout']);
});

// ==========================================
// INFORMASI ESDM (PUBLIK)
// ==========================================

Route::get('/informasi', [InformationController::class, 'index']);
Route::get('/informasi/kategori', [InformationController::class, 'categories']);
Route::get('/informasi/{slug}', [InformationController::class, 'show']);

// ==========================================
// INFORMASI ADMIN DAN DATA PEGAWAI
// super_admin dan admin_informasi
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_informasi'])
    ->prefix('admin')
    ->group(function () {
        Route::get('/informasi', [InformationController::class, 'adminIndex']);
        Route::post('/informasi', [InformationController::class, 'adminStore']);
        Route::put('/informasi/{id}', [InformationController::class, 'adminUpdate']);
        Route::delete('/informasi/{id}', [InformationController::class, 'adminDestroy']);

        Route::get('/pegawai', [PegawaiController::class, 'index']);
        Route::get('/pegawai/{id}', [PegawaiController::class, 'show']);
        Route::post('/pegawai', [PegawaiController::class, 'store']);
        Route::put('/pegawai/{id}', [PegawaiController::class, 'update']);
        Route::delete('/pegawai/{id}', [PegawaiController::class, 'destroy']);
    });

// ==========================================
// PENGADUAN MASYARAKAT (PUBLIK)
// ==========================================

Route::post('/pengaduan', [PengaduanController::class, 'store']);
Route::post('/pengaduan/cek-status', [PengaduanController::class, 'checkStatus']);

// ==========================================
// PENGADUAN ADMIN
// super_admin dan admin_pengaduan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_pengaduan'])
    ->prefix('admin')
    ->group(function () {
        Route::get('/pengaduan', [PengaduanController::class, 'adminIndex']);
        Route::get('/pengaduan/{id}', [PengaduanController::class, 'adminShow']);
        Route::put('/pengaduan/{id}', [PengaduanController::class, 'adminUpdate']);

        Route::delete('/pengaduan/{id}', [PengaduanController::class, 'adminDestroy']);
    });

// ==========================================
// PENGAJUAN BANTUAN (PUBLIK)
// ==========================================

Route::post('/pengajuan-bantuan', [BantuanController::class, 'store']);
Route::post('/pengajuan-bantuan/cek-status', [BantuanController::class, 'checkStatus']);

// ==========================================
// PENGAJUAN BANTUAN ADMIN
// super_admin dan admin_bantuan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_bantuan'])
    ->prefix('admin')
    ->group(function () {
        Route::get('/pengajuan-bantuan', [BantuanController::class, 'adminIndex']);

        Route::get('/pengajuan-bantuan/{id}', [BantuanController::class, 'adminShow']);

        // Preview dokumen PDF, JPG, JPEG, dan PNG.
        Route::get(
            '/pengajuan-bantuan/{id}/dokumen/{jenis}',
            [BantuanController::class, 'adminPreviewDocument']
        );

        Route::put('/pengajuan-bantuan/{id}', [BantuanController::class, 'adminUpdate']);

        Route::delete('/pengajuan-bantuan/{id}', [BantuanController::class, 'adminDestroy']);
    });

// ==========================================
// LAYANAN ONLINE (PUBLIK)
// ==========================================

Route::get('/layanan', [LayananController::class, 'index']);
Route::get('/layanan/{id}', [LayananController::class, 'show']);
Route::post('/pengajuan-layanan', [LayananController::class, 'store']);

// ==========================================
// LAYANAN ONLINE ADMIN
// super_admin dan admin_layanan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_layanan'])
    ->prefix('admin')
    ->group(function () {
        Route::get('/layanan', [LayananController::class, 'masterIndex']);
        Route::get('/layanan/bidang', [LayananController::class, 'bidangIndex']);
        Route::post('/layanan', [LayananController::class, 'masterStore']);
        Route::get('/layanan/{id}', [LayananController::class, 'masterShow']);
        Route::put('/layanan/{id}', [LayananController::class, 'masterUpdate']);
        Route::delete('/layanan/{id}', [LayananController::class, 'masterDestroy']);    

        Route::get('/pengajuan-layanan', [LayananController::class, 'adminIndex']);
        Route::get('/pengajuan-layanan/{id}', [LayananController::class, 'adminShow']);
        Route::put('/pengajuan-layanan/{id}', [LayananController::class, 'adminUpdate']);
    });

// ==========================================
// MONITORING PENGAJUAN BANTUAN
// super_admin dan admin_bantuan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_bantuan'])
    ->prefix('admin/monitoring')
    ->group(function () {
        Route::get('/bantuan', [MonitoringApiController::class, 'bantuan']);
        Route::get('/bantuan/{id}', [MonitoringApiController::class, 'bantuanDetail']);
    });

// ==========================================
// MONITORING PENGAJUAN LAYANAN
// super_admin dan admin_layanan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_layanan'])
    ->prefix('admin/monitoring')
    ->group(function () {
        Route::get('/layanan', [MonitoringApiController::class, 'layanan']);
    });

// ==========================================
// MONITORING PENGADUAN
// super_admin dan admin_pengaduan
// ==========================================

Route::middleware(['auth:sanctum', 'role:super_admin,admin_pengaduan'])
    ->prefix('admin/monitoring')
    ->group(function () {
        Route::get('/pengaduan', [MonitoringApiController::class, 'pengaduan']);
    });
