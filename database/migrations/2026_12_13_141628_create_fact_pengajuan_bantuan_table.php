
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fact_pengajuan_bantuan', function (Blueprint $table) {
            $table->id('fact_key');

            $table->foreignId('pengajuan_bantuan_id')
                ->unique()
                ->constrained('pengajuan_bantuan')
                ->cascadeOnDelete();

            $table->foreignId('wilayah_key')
                ->constrained('dim_wilayah_bantuan', 'wilayah_key');

            $table->foreignId('status_key')
                ->constrained('dim_status_bantuan', 'status_key');

            $table->date('tanggal_pengajuan');

            $table->unsignedInteger('jumlah_pengajuan')->default(1);

            $table->timestamps();

            $table->index('tanggal_pengajuan');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fact_pengajuan_bantuan');
    }
};
