<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Detail Pegawai | Admin SICANTIK</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        :root {
            --charcoal: #292F36;
            --copper: #C66B32;
            --warm-white: #F5F5F3;
            --gray: #68717A;
            --border: #E3E5E6;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            background: var(--warm-white);
            color: var(--charcoal);
            font-family: 'Inter', sans-serif;
        }

        .navbar {
            min-height: 76px;
            padding: 11px 0;
            background: var(--charcoal);
            border-bottom: 3px solid var(--copper);
        }

        .navbar .container-fluid {
            padding-left: clamp(16px, 3vw, 42px);
            padding-right: clamp(16px, 3vw, 42px);
        }

        .navbar-brand {
            display: flex;
            align-items: center;
            gap: 13px;
            color: white;
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 16px;
            font-weight: 800;
        }

        .brand-logo {
            width: 46px;
            height: 46px;
            padding: 4px;
            border-radius: 10px;
            background: white;
        }

        .brand-logo img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        .brand-text small {
            display: block;
            margin-top: 3px;
            color: #D1D7DB;
            font-size: 9px;
            font-weight: 500;
            letter-spacing: 1px;
        }

        .btn-logout {
            padding: 9px 16px;
            border: 1px solid rgba(255,255,255,.35);
            border-radius: 9px;
            background: rgba(255,255,255,.07);
            color: white;
            font-size: 12px;
            font-weight: 700;
        }

        .main-container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 32px 20px 50px;
        }

        .page-title {
            margin: 0;
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: clamp(23px, 3vw, 31px);
            font-weight: 800;
        }

        .page-description {
            margin-top: 7px;
            color: var(--gray);
            font-size: 13px;
        }

        .detail-card {
            padding: 26px;
            border: 1px solid rgba(41,47,54,.05);
            border-radius: 16px;
            background: white;
            box-shadow: 0 9px 28px rgba(41,47,54,.055);
        }

        .section-title {
            margin: 25px 0 18px;
            padding-bottom: 11px;
            border-bottom: 1px solid var(--border);
            color: var(--charcoal);
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 15px;
            font-weight: 800;
        }

        .detail-item {
            margin-bottom: 19px;
        }

        .field-label {
            margin-bottom: 6px;
            color: var(--gray);
            font-size: 11px;
        }

        .field-value {
            font-size: 13px;
            font-weight: 700;
            overflow-wrap: anywhere;
        }

        .btn-back,
        .btn-edit {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            text-decoration: none;
        }

        .btn-back {
            border: 1px solid var(--border);
            background: white;
            color: var(--charcoal);
        }

        .btn-edit {
            border: 1px solid var(--copper);
            background: var(--copper);
            color: white;
        }

        .btn-edit:hover {
            background: #A95325;
            color: white;
        }

        @media (max-width: 576px) {
            .main-container {
                padding: 23px 13px 35px;
            }

            .detail-card {
                padding: 18px;
            }

            .navbar-brand {
                font-size: 13px;
            }

            .brand-logo {
                width: 40px;
                height: 40px;
            }

            .brand-text small {
                font-size: 8px;
            }
        }
    </style>
</head>

<body>

<nav class="navbar navbar-dark">
    <div class="container-fluid">

        <a class="navbar-brand text-decoration-none"
           href="{{ route('admin.informasi.index') }}">

            <div class="brand-logo">
                <img
                    src="{{ asset('images/logo-sulawesi-tengah.png') }}"
                    alt="Logo Provinsi Sulawesi Tengah"
                >
            </div>

            <div class="brand-text">
                ADMIN SICANTIK
                <small>DINAS ESDM PROVINSI SULAWESI TENGAH</small>
            </div>

        </a>

        <form action="{{ route('admin.logout') }}" method="POST">
            @csrf

            <button type="submit" class="btn-logout">
                <i class="fa-solid fa-right-from-bracket"></i>
                Logout
            </button>
        </form>

    </div>
</nav>

<main class="main-container">

    <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">

        <div>
            <h1 class="page-title">Detail Pegawai</h1>

            <p class="page-description">
                Informasi lengkap data kepegawaian ESDM.
            </p>
        </div>

        <div class="d-flex flex-wrap gap-2">

            <a
                href="{{ route('admin.informasi.index') }}"
                class="btn-back"
            >
                <i class="fa-solid fa-arrow-left"></i>
                Kembali
            </a>

            <a
                href="{{ route('admin.informasi.edit', $pegawai) }}"
                class="btn-edit"
            >
                <i class="fa-solid fa-pen-to-square"></i>
                Edit Pegawai
            </a>

        </div>

    </div>

    <section class="detail-card">

        <div class="mb-3">
            <h4 class="fw-bold mb-1">
                {{ $pegawai->nama ?: '-' }}
            </h4>

            <div class="text-secondary small">
                NIP: {{ $pegawai->nip ?: '-' }}
            </div>
        </div>

        <!-- INFORMASI PRIBADI -->

        <h2 class="section-title">
            Informasi Pribadi
        </h2>

        <div class="row">

            <div class="col-md-4 detail-item">
                <div class="field-label">Nama Lengkap</div>
                <div class="field-value">
                    {{ $pegawai->nama ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">NIP</div>
                <div class="field-value">
                    {{ $pegawai->nip ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Jenis Kelamin</div>
                <div class="field-value">
                    {{ $pegawai->jenis_kelamin ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Tempat Lahir</div>
                <div class="field-value">
                    {{ $pegawai->tempat_lahir ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Tanggal Lahir</div>
                <div class="field-value">
                    {{ $pegawai->tanggal_lahir
                        ? \Carbon\Carbon::parse($pegawai->tanggal_lahir)->format('d/m/Y')
                        : '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Pendidikan Terakhir</div>
                <div class="field-value">
                    {{ $pegawai->pendidikan_terakhir ?: '-' }}
                </div>
            </div>

        </div>

        <!-- INFORMASI KEPEGAWAIAN -->

        <h2 class="section-title">
            Informasi Kepegawaian
        </h2>

        <div class="row">

            <div class="col-md-4 detail-item">
                <div class="field-label">Status Kepegawaian</div>
                <div class="field-value">
                    {{ $pegawai->status_kepegawaian ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Status Pegawai</div>
                <div class="field-value">
                    {{ $pegawai->status_pegawai
                        ? ucfirst($pegawai->status_pegawai)
                        : '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Jabatan</div>
                <div class="field-value">
                    {{ $pegawai->jabatan ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Jenis Jabatan</div>
                <div class="field-value">
                    {{ $pegawai->jenis_jabatan ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Unit Kerja</div>
                <div class="field-value">
                    {{ $pegawai->unit_kerja ?: '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Pangkat/Golongan</div>
                <div class="field-value">
                    {{ $pegawai->pangkat_golongan ?: '-' }}
                </div>
            </div>

        </div>

        <!-- MASA KERJA DAN PENSIUN -->

        <h2 class="section-title">
            Masa Kerja dan Pensiun
        </h2>

        <div class="row">

            <div class="col-md-4 detail-item">
                <div class="field-label">Tanggal Mulai Kerja</div>
                <div class="field-value">
                    {{ $pegawai->tanggal_mulai_kerja
                        ? \Carbon\Carbon::parse($pegawai->tanggal_mulai_kerja)->format('d/m/Y')
                        : '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Tanggal Mulai Jabatan</div>
                <div class="field-value">
                    {{ $pegawai->tanggal_mulai_jabatan
                        ? \Carbon\Carbon::parse($pegawai->tanggal_mulai_jabatan)->format('d/m/Y')
                        : '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Batas Usia Pensiun</div>
                <div class="field-value">
                    {{ $pegawai->batas_usia_pensiun
                        ? $pegawai->batas_usia_pensiun . ' Tahun'
                        : '-' }}
                </div>
            </div>

            <div class="col-md-4 detail-item">
                <div class="field-label">Tanggal Pensiun</div>
                <div class="field-value">
                    {{ $pegawai->tanggal_pensiun
                        ? \Carbon\Carbon::parse($pegawai->tanggal_pensiun)->format('d/m/Y')
                        : '-' }}
                </div>
            </div>

        </div>

        <!-- KETERANGAN -->

        <h2 class="section-title">
            Keterangan
        </h2>

        <p class="mb-0" style="white-space: pre-line;">
            {{ $pegawai->keterangan ?: 'Tidak ada keterangan.' }}
        </p>

    </section>

</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>