<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fact_pengajuan', function (Blueprint $table) {
            $table->id('fact_id');

            $table->unsignedBigInteger('pengajuan_id')->unique();
            $table->unsignedBigInteger('layanan_key');
            $table->unsignedBigInteger('status_key');

            $table->dateTime('tanggal_pengajuan');
            $table->integer('jumlah_pengajuan')->default(1);

            $table->timestamps();

            $table->foreign('layanan_key')
                ->references('layanan_key')
                ->on('dim_layanan')
                ->cascadeOnDelete();

            $table->foreign('status_key')
                ->references('status_key')
                ->on('dim_status')
                ->restrictOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fact_pengajuan');
    }
};
