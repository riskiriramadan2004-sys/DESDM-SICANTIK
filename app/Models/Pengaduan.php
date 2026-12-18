<?php

namespace App\Models;

use App\Services\PengaduanWarehouseService;
use Illuminate\Database\Eloquent\Model;

class Pengaduan extends Model
{
    protected $table = 'pengaduans';

    protected $fillable = [
        'nomor_pengaduan',
        'nama_lengkap',
        'nomor_hp',
        'kategori',
        'judul',
        'isi_pengaduan',
        'foto',
        'dokumen',
        'status',
        'tanggapan',
    ];

    protected static function booted(): void
    {
        static::created(function (Pengaduan $pengaduan) {
            app(PengaduanWarehouseService::class)
                ->sync($pengaduan);
        });

        static::updated(function (Pengaduan $pengaduan) {
            app(PengaduanWarehouseService::class)
                ->sync($pengaduan);
        });

        static::deleted(function (Pengaduan $pengaduan) {
            app(PengaduanWarehouseService::class)
                ->delete($pengaduan->id);
        });
    }
}
