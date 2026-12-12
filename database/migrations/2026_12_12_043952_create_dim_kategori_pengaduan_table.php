
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('dim_kategori_pengaduan', function (Blueprint $table) {
            $table->id('kategori_key');
            $table->string('nama_kategori')->unique();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('dim_kategori_pengaduan');
    }
};
