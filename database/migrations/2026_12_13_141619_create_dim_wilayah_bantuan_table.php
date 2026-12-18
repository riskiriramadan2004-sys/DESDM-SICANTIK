
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('dim_wilayah_bantuan', function (Blueprint $table) {
            $table->id('wilayah_key');

            $table->string('kabupaten_kota')->unique();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('dim_wilayah_bantuan');
    }
};
