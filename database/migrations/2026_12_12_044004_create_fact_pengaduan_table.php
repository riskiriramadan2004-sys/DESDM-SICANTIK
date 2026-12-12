
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('fact_pengaduan', function (Blueprint $table) {
            $table->id('fact_id');

            $table->unsignedBigInteger('pengaduan_id')->unique();
            $table->unsignedBigInteger('kategori_key');
            $table->unsignedBigInteger('status_key');

            $table->dateTime('tanggal_pengaduan');
            $table->integer('jumlah_pengaduan')->default(1);

            $table->timestamps();

            $table->foreign('kategori_key')
                ->references('kategori_key')
                ->on('dim_kategori_pengaduan')
                ->restrictOnDelete();

            $table->foreign('status_key')
                ->references('status_key')
                ->on('dim_status_pengaduan')
                ->restrictOnDelete();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fact_pengaduan');
    }
};
