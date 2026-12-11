<?php

use App\Models\PengajuanLayanan;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Auth\Middleware\Authenticate;

beforeEach(function () {
    Schema::dropIfExists('pengajuan_layanans');
    Schema::create('pengajuan_layanans', function (Blueprint $table) {
        $table->id();
        $table->unsignedBigInteger('layanan_id');
        $table->string('nomor_pengajuan')->unique();
        $table->string('jenis_pemohon')->default('perorangan');
        $table->string('nama_lengkap');
        $table->string('nama_instansi')->nullable();
        $table->string('nomor_hp', 20);
        $table->text('alamat');
        $table->text('keperluan');
        $table->string('status')->default('Menunggu Verifikasi');
        $table->text('catatan_petugas')->nullable();
        $table->timestamps();
    });

    // Pengujian difokuskan pada validasi, bukan autentikasi.
    $this->withoutMiddleware(Authenticate::class);
});

function buatPengajuanUntukTes(): PengajuanLayanan
{
    return PengajuanLayanan::create([
        'layanan_id' => 1,
        'nomor_pengajuan' => 'QA-' . uniqid(),
        'jenis_pemohon' => 'perorangan',
        'nama_lengkap' => 'Pengguna Pengujian',
        'nama_instansi' => null,
        'nomor_hp' => '081234567890',
        'alamat' => 'Alamat pengujian',
        'keperluan' => 'Keperluan pengujian',
        'status' => 'Menunggu Verifikasi',
    ]);
}

test('QA-11 status kosong harus ditolak', function () {
    $pengajuan = buatPengajuanUntukTes();

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => '',
            'keterangan' => '',
        ]
    );

    $response->assertSessionHasErrors('status');

    expect($pengajuan->fresh()->status)
        ->toBe('Menunggu Verifikasi');
});

test('QA-12 status tidak valid harus ditolak', function () {
    $pengajuan = buatPengajuanUntukTes();

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => 'Selesai',
            'keterangan' => '',
        ]
    );

    $response->assertSessionHasErrors('status');

    expect($pengajuan->fresh()->status)
        ->toBe('Menunggu Verifikasi');
});

test('QA-13 keterangan lebih dari 1000 karakter harus ditolak', function () {
    $pengajuan = buatPengajuanUntukTes();

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => 'Diverifikasi',
            'keterangan' => str_repeat('A', 1001),
        ]
    );

    $response->assertSessionHasErrors('keterangan');

    expect($pengajuan->fresh()->status)
        ->toBe('Menunggu Verifikasi');
});


test('QA-14 status valid dan catatan petugas berhasil disimpan', function () {
    $pengajuan = buatPengajuanUntukTes();

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => 'Diverifikasi',
            'keterangan' => 'Dokumen pengajuan telah diperiksa petugas.',
        ]
    );

    $response->assertRedirect(
        route('admin.pengajuan-layanan.show', $pengajuan->id)
    );

    $response->assertSessionHas(
        'success',
        'Status pengajuan layanan berhasil diperbarui.'
    );

    $pengajuan->refresh();

    expect($pengajuan->status)
        ->toBe('Diverifikasi')
        ->and($pengajuan->catatan_petugas)
        ->toBe('Dokumen pengajuan telah diperiksa petugas.');
});

test('QA-15 keterangan petugas boleh dikosongkan', function () {
    $pengajuan = buatPengajuanUntukTes();

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => 'Disetujui',
            'keterangan' => '',
        ]
    );

    $response->assertRedirect(
        route('admin.pengajuan-layanan.show', $pengajuan->id)
    );

    $response->assertSessionHas(
        'success',
        'Status pengajuan layanan berhasil diperbarui.'
    );

    $pengajuan->refresh();

    expect($pengajuan->status)
        ->toBe('Disetujui')
        ->and($pengajuan->catatan_petugas)
        ->toBeNull();
});



test('QA-16 seluruh pilihan status resmi dapat disimpan', function () {
    $daftarStatus = [
        'Menunggu Verifikasi',
        'Diverifikasi',
        'Disetujui',
        'Ditolak',
    ];

    foreach ($daftarStatus as $status) {
        $pengajuan = buatPengajuanUntukTes();

        $response = $this->put(
            route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
            [
                'status' => $status,
                'keterangan' => 'Pengujian status resmi.',
            ]
        );

        $response->assertRedirect(
            route('admin.pengajuan-layanan.show', $pengajuan->id)
        );

        $response->assertSessionHas(
            'success',
            'Status pengajuan layanan berhasil diperbarui.'
        );

        expect($pengajuan->fresh()->status)->toBe($status);
    }
});


test('QA-17 keterangan tepat 1000 karakter diterima', function () {
    $pengajuan = buatPengajuanUntukTes();

    $keterangan = str_repeat('A', 1000);

    $response = $this->put(
        route('admin.pengajuan-layanan.verifikasi', $pengajuan->id),
        [
            'status' => 'Diverifikasi',
            'keterangan' => $keterangan,
        ]
    );

    $response->assertRedirect(
        route('admin.pengajuan-layanan.show', $pengajuan->id)
    );

    $pengajuan->refresh();

    expect($pengajuan->status)
        ->toBe('Diverifikasi')
        ->and(strlen($pengajuan->catatan_petugas))
        ->toBe(1000);
});
