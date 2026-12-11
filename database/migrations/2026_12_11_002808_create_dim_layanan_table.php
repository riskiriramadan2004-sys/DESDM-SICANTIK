<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('dim_layanan', function (Blueprint $table) {
            $table->id('layanan_key');
            $table->unsignedBigInteger('layanan_id')->unique();
            $table->string('nama_layanan');
            $table->boolean('layanan_aktif')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('dim_layanan');
    }
};
