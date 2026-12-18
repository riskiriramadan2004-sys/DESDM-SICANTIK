
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        /*
        |--------------------------------------------------------------------------
        | DIMENSI PEGAWAI
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_pegawai', function (Blueprint $table) {
            $table->id('pegawai_key');
            $table->unsignedBigInteger('pegawai_id')->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI JENIS KELAMIN
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_jenis_kelamin', function (Blueprint $table) {
            $table->id('gender_key');
            $table->string('jenis_kelamin', 30)->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI PENDIDIKAN
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_pendidikan', function (Blueprint $table) {
            $table->id('pendidikan_key');
            $table->string('pendidikan_terakhir', 100)->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI STATUS KEPEGAWAIAN
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_status_kepegawaian', function (Blueprint $table) {
            $table->id('status_kepegawaian_key');
            $table->string('status_kepegawaian', 50)->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI STATUS PEGAWAI
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_status_pegawai', function (Blueprint $table) {
            $table->id('status_pegawai_key');
            $table->string('status_pegawai', 30)->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI UNIT KERJA
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_unit_kerja', function (Blueprint $table) {
            $table->id('unit_kerja_key');
            $table->string('unit_kerja', 150)->unique();
            $table->timestamps();
        });

        /*
        |--------------------------------------------------------------------------
        | DIMENSI JABATAN
        |--------------------------------------------------------------------------
        */
        Schema::create('dim_jabatan', function (Blueprint $table) {
            $table->id('jabatan_key');
            $table->string('jabatan', 150);
            $table->string('jenis_jabatan', 50)->nullable();
            $table->timestamps();

            $table->unique(['jabatan', 'jenis_jabatan']);
        });

        /*
        |--------------------------------------------------------------------------
        | FAKTA KEPEGAWAIAN
        |--------------------------------------------------------------------------
        */
        Schema::create('fact_kepegawaian', function (Blueprint $table) {
            $table->id('fact_key');

            $table->unsignedBigInteger('pegawai_key');
            $table->unsignedBigInteger('gender_key')->nullable();
            $table->unsignedBigInteger('pendidikan_key')->nullable();
            $table->unsignedBigInteger('status_kepegawaian_key')->nullable();
            $table->unsignedBigInteger('status_pegawai_key')->nullable();
            $table->unsignedBigInteger('unit_kerja_key')->nullable();
            $table->unsignedBigInteger('jabatan_key')->nullable();

            $table->date('tanggal_snapshot');
            $table->date('tanggal_lahir')->nullable();
            $table->date('tanggal_mulai_kerja')->nullable();
            $table->date('tanggal_mulai_jabatan')->nullable();
            $table->date('tanggal_pensiun')->nullable();

            $table->unsignedTinyInteger('batas_usia_pensiun')->nullable();
            $table->unsignedSmallInteger('umur_tahun')->nullable();
            $table->unsignedSmallInteger('masa_kerja_tahun')->nullable();

            $table->unsignedInteger('jumlah_pegawai')->default(1);

            $table->timestamps();

            $table->unique(
                ['pegawai_key', 'tanggal_snapshot'],
                'fact_kepegawaian_pegawai_snapshot_unique'
            );

            $table->foreign('pegawai_key')
                ->references('pegawai_key')
                ->on('dim_pegawai')
                ->cascadeOnDelete();

            $table->foreign('gender_key')
                ->references('gender_key')
                ->on('dim_jenis_kelamin');

            $table->foreign('pendidikan_key')
                ->references('pendidikan_key')
                ->on('dim_pendidikan');

            $table->foreign('status_kepegawaian_key')
                ->references('status_kepegawaian_key')
                ->on('dim_status_kepegawaian');

            $table->foreign('status_pegawai_key')
                ->references('status_pegawai_key')
                ->on('dim_status_pegawai');

            $table->foreign('unit_kerja_key')
                ->references('unit_kerja_key')
                ->on('dim_unit_kerja');

            $table->foreign('jabatan_key')
                ->references('jabatan_key')
                ->on('dim_jabatan');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fact_kepegawaian');
        Schema::dropIfExists('dim_jabatan');
        Schema::dropIfExists('dim_unit_kerja');
        Schema::dropIfExists('dim_status_pegawai');
        Schema::dropIfExists('dim_status_kepegawaian');
        Schema::dropIfExists('dim_pendidikan');
        Schema::dropIfExists('dim_jenis_kelamin');
        Schema::dropIfExists('dim_pegawai');
    }
};
