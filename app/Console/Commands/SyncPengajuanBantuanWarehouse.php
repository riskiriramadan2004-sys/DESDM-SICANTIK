<?php

namespace App\Console\Commands;

use App\Models\PengajuanBantuan;
use App\Services\PengajuanBantuanWarehouseService;
use Illuminate\Console\Command;

class SyncPengajuanBantuanWarehouse extends Command
{
    protected $signature = 'app:sync-pengajuan-bantuan-warehouse';

    protected $description = 'Sinkronisasi data pengajuan Bantuan Listrik ke data warehouse';

    public function handle(
        PengajuanBantuanWarehouseService $warehouseService
    ): int {
        $total = 0;

        PengajuanBantuan::query()
            ->orderBy('id')
            ->chunkById(100, function ($pengajuans) use (
                $warehouseService,
                &$total
            ) {
                foreach ($pengajuans as $pengajuan) {
                    $warehouseService->sync($pengajuan);
                    $total++;
                }
            });

        $this->info(
            "Sinkronisasi selesai. Total pengajuan diproses: {$total}"
        );

        return self::SUCCESS;
    }
}
