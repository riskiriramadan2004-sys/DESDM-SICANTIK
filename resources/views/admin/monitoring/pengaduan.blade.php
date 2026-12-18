
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>Monitoring Pengaduan | SICANTIK ESDM</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Playfair+Display:wght@500;600;700&display=swap" rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <style>
        :root {
            --charcoal: #292F36;
            --charcoal-light: #343D46;
            --copper: #C66B32;
            --copper-dark: #A95425;
            --copper-light: #F8EAE1;
            --white: #FFFFFF;
            --off-white: #F5F5F3;
            --text: #30363D;
            --muted: #7B8289;
            --border: #E8E6E1;
            --green: #267B5E;
            --green-bg: #E8F4ED;
            --shadow: 0 8px 28px rgba(41, 47, 54, .045);
        }

        * {
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        body {
            margin: 0;
            background: var(--off-white);
            color: var(--text);
            font-family: 'DM Sans', sans-serif;
            font-size: 14px;
            line-height: 1.6;
        }

        a {
            color: inherit;
            text-decoration: none;
        }

        button, input, select {
            font: inherit;
        }

        button:focus-visible,
        a:focus-visible,
        input:focus-visible,
        select:focus-visible {
            outline: 3px solid rgba(198, 107, 50, .35);
            outline-offset: 2px;
        }

        /* TOPBAR */

        .topbar {
            position: sticky;
            top: 0;
            z-index: 30;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            min-height: 82px;
            padding: 15px clamp(20px, 4vw, 55px);
            background: rgba(255,255,255,.96);
            border-bottom: 1px solid var(--border);
            backdrop-filter: blur(12px);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 13px;
        }

        .brand-mark {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 44px;
    height: 52px;
    flex-shrink: 0;
    background: transparent;
    border-radius: 0;
    overflow: hidden;
}

.brand-mark img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: contain;
}

        .brand-name {
            color: var(--charcoal);
            font-size: 17px;
            font-weight: 800;
            letter-spacing: 1.3px;
            line-height: 1.4;
        }

        .brand-subtitle {
            color: var(--muted);
            font-size: 10px;
            letter-spacing: 1.5px;
        }

        .admin-label {
            padding: 8px 14px;
            border: 1px solid var(--border);
            border-radius: 30px;
            background: #FAFAF9;
            color: var(--charcoal);
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1px;
        }

        /* MAIN CONTAINER */

        .page-container {
            width: 100%;
            max-width: 1550px;
            margin: 0 auto;
            padding: 30px clamp(20px, 4vw, 55px) 45px;
        }

        .breadcrumb-custom {
            display: flex;
            flex-wrap: wrap;
            gap: 9px;
            margin-bottom: 23px;
            color: var(--muted);
            font-size: 11px;
        }

        .breadcrumb-custom a {
            color: var(--copper-dark);
            font-weight: 700;
        }

        .breadcrumb-custom a:hover {
            text-decoration: underline;
        }

        /* PAGE HEADING */

        .page-heading {
            position: relative;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            overflow: hidden;
            margin-bottom: 25px;
            padding: clamp(24px, 3vw, 35px);
            border-radius: 15px;
            background: var(--charcoal);
            color: white;
            box-shadow: var(--shadow);
        }

        .page-heading::after {
            position: absolute;
            top: -95px;
            right: -30px;
            width: 250px;
            height: 250px;
            border: 1px solid rgba(198,107,50,.3);
            border-radius: 50%;
            content: "";
            pointer-events: none;
        }

        .heading-content {
            position: relative;
            z-index: 1;
        }

        .eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            margin-bottom: 10px;
            color: #E9A578;
            font-size: 10px;
            font-weight: 800;
            letter-spacing: 1.8px;
            text-transform: uppercase;
        }

        .eyebrow::before {
            width: 23px;
            height: 2px;
            background: var(--copper);
            content: "";
        }

        .page-heading h1 {
            margin: 0 0 8px;
            font-family: 'Playfair Display', serif;
            font-size: clamp(26px, 3vw, 36px);
            font-weight: 600;
        }

        .page-heading p {
            max-width: 650px;
            margin: 0;
            color: #CDD1D5;
            font-size: 12px;
            line-height: 1.9;
        }

        .btn-back {
            position: relative;
            z-index: 1;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            flex-shrink: 0;
            padding: 11px 16px;
            border: 1px solid rgba(255,255,255,.25);
            border-radius: 9px;
            background: rgba(255,255,255,.08);
            color: white;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
            transition: .2s ease;
        }

        .btn-back:hover {
            border-color: var(--copper);
            background: var(--copper);
            color: white;
        }

        /* SUMMARY */

        .summary-card {
            height: 100%;
            padding: 21px;
            border: 1px solid var(--border);
            border-radius: 13px;
            background: white;
            box-shadow: var(--shadow);
            transition: transform .2s ease;
        }

        .summary-card:hover {
            transform: translateY(-3px);
        }

        .summary-label {
            margin-bottom: 8px;
            color: var(--muted);
            font-size: 11px;
            font-weight: 700;
        }

        .summary-number {
            color: var(--charcoal);
            font-size: 29px;
            font-weight: 800;
            line-height: 1.3;
        }

        .summary-caption {
            margin-top: 5px;
            color: #989DA2;
            font-size: 10px;
        }

        .summary-icon {
            display: grid;
            place-items: center;
            width: 44px;
            height: 44px;
            border-radius: 11px;
            background: var(--copper-light);
            color: var(--copper-dark);
            font-size: 20px;
            font-weight: 700;
        }

        /* CONTENT CARDS */

        .content-card {
            margin-bottom: 22px;
            padding: 23px;
            border: 1px solid var(--border);
            border-radius: 14px;
            background: white;
            box-shadow: var(--shadow);
        }

        .section-title {
            margin-bottom: 5px;
            color: var(--charcoal);
            font-size: 15px;
            font-weight: 800;
        }

        .section-description {
            margin-bottom: 20px;
            color: var(--muted);
            font-size: 11px;
            line-height: 1.8;
        }

        /* BUSINESS INTELLIGENCE */

        .bi-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin: 29px 0 17px;
        }

        .bi-tag {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 11px;
            border-radius: 30px;
            background: var(--copper-light);
            color: var(--copper-dark);
            font-size: 9px;
            font-weight: 800;
            letter-spacing: .7px;
            white-space: nowrap;
        }

        .bi-kpi-card {
            height: 100%;
            padding: 19px;
            border: 1px solid var(--border);
            border-radius: 12px;
            background: white;
            box-shadow: var(--shadow);
            transition: transform .2s ease;
        }

        .bi-kpi-card:hover {
            transform: translateY(-3px);
        }

        .bi-kpi-label {
            margin-bottom: 8px;
            color: var(--muted);
            font-size: 10px;
            font-weight: 700;
        }

        .bi-kpi-value {
            color: var(--charcoal);
            font-size: clamp(23px, 2vw, 29px);
            font-weight: 800;
            line-height: 1.3;
        }

        .bi-kpi-note {
            margin-top: 6px;
            color: #989DA2;
            font-size: 10px;
        }

        .bi-chart-wrap {
            position: relative;
            width: 100%;
            min-height: 280px;
        }

        .bi-chart-wrap.trend {
            min-height: 320px;
        }

        .bi-empty {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 250px;
            padding: 20px;
            color: var(--muted);
            font-size: 11px;
            text-align: center;
        }

        /* FILTER */

        .form-label {
            margin-bottom: 7px;
            color: var(--charcoal);
            font-size: 11px;
            font-weight: 700;
        }

        .form-control,
        .form-select {
            min-height: 42px;
            border: 1px solid var(--border);
            border-radius: 8px;
            font-family: inherit;
            font-size: 11px;
            box-shadow: none !important;
        }

        .form-control:focus,
        .form-select:focus {
            border-color: var(--copper);
        }

        .btn-filter,
        .btn-reset {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 100%;
            min-height: 42px;
            border-radius: 8px;
            font-size: 11px;
            font-weight: 700;
            transition: .2s ease;
        }

        .btn-filter {
            border: 1px solid var(--charcoal);
            background: var(--charcoal);
            color: white;
        }

        .btn-filter:hover {
            border-color: var(--copper);
            background: var(--copper);
            color: white;
        }

        .btn-reset {
            border: 1px solid var(--border);
            background: white;
            color: var(--charcoal);
        }

        .btn-reset:hover {
            border-color: var(--copper);
            color: var(--copper-dark);
        }

        /* TABLE */

        .table-responsive {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 10px;
        }

        .table {
            min-width: 950px;
            margin-bottom: 0;
        }

        .table thead th {
            padding: 14px;
            border-bottom: 1px solid var(--border);
            background: #F7F7F5;
            color: #666E75;
            font-size: 9px;
            font-weight: 800;
            letter-spacing: .7px;
            text-transform: uppercase;
            white-space: nowrap;
        }

        .table tbody td {
            padding: 15px 14px;
            border-bottom: 1px solid #F0F0ED;
            color: var(--text);
            font-size: 11px;
            vertical-align: middle;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .table tbody tr:hover {
            background: #FCFAF8;
        }

        .number-cell {
            color: var(--muted);
            font-weight: 700;
        }

        .complaint-number {
            color: var(--copper-dark);
            font-weight: 800;
        }

        .name-cell {
            color: var(--charcoal);
            font-weight: 700;
        }

        .category-cell {
            color: #626970;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 10px;
            border-radius: 30px;
            font-size: 9px;
            font-weight: 800;
            white-space: nowrap;
        }

        .status-badge::before {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: currentColor;
            content: "";
        }

        .status-baru {
            background: #EAF1FA;
            color: #3566A8;
        }

        .status-diproses {
            background: #FFF3DE;
            color: #A66A18;
        }

        .status-selesai {
            background: #E4F3E9;
            color: #28734E;
        }

        .status-default {
            background: #EFF0F1;
            color: #646B72;
        }

        .empty-state {
            padding: 45px 20px !important;
            color: var(--muted);
            text-align: center;
        }

        .empty-state strong {
            display: block;
            margin-bottom: 5px;
            color: var(--charcoal);
            font-size: 13px;
        }

        .empty-icon {
            display: block;
            margin-bottom: 10px;
            color: var(--copper);
            font-size: 27px;
        }

        .result-info {
            color: var(--muted);
            font-size: 10px;
        }

        /* PAGINATION */

        .pagination-wrapper {
            padding-top: 20px;
        }

        .pagination {
            margin-bottom: 0;
        }

        .pagination .page-link {
            border-color: var(--border);
            color: var(--charcoal);
            font-size: 11px;
        }

        .pagination .active .page-link {
            border-color: var(--copper);
            background: var(--copper);
            color: white;
        }

        /* FOOTER */

        .footer-note {
            margin-top: 30px;
            padding-top: 18px;
            border-top: 1px solid var(--border);
            color: #92979C;
            font-size: 10px;
            text-align: center;
        }

        /* RESPONSIVE */

        @media(max-width: 900px) {
            .page-heading {
                align-items: flex-start;
                flex-direction: column;
            }

            .btn-back {
                align-self: flex-start;
            }
        }

        @media(max-width: 768px) {
            .page-container {
                padding: 23px 17px 35px;
            }

            .topbar {
                min-height: 72px;
                padding: 12px 17px;
            }

            .admin-label {
                display: none;
            }

            .content-card {
                padding: 18px;
            }

            .summary-card {
                padding: 17px;
            }

            .bi-heading {
                align-items: flex-start;
                flex-direction: column;
            }

            .bi-chart-wrap {
                min-height: 240px;
            }

            .bi-chart-wrap.trend {
                min-height: 270px;
            }
        }

        @media(max-width: 480px) {
            .brand-name {
                font-size: 15px;
            }

            .brand-mark {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 44px;
    height: 52px;
    flex-shrink: 0;
    background: transparent;
    border-radius: 0;
    overflow: hidden;
}

.brand-mark img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: contain;
}

            .page-heading {
                padding: 23px 19px;
            }

            .page-heading h1 {
                font-size: 27px;
            }

            .summary-number {
                font-size: 25px;
            }
        }

        @media(prefers-reduced-motion: reduce) {
            *,
            *::before,
            *::after {
                scroll-behavior: auto !important;
                transition-duration: .01ms !important;
            }
        }
    </style>
</head>

<body>

    {{-- TOPBAR --}}
    <header class="topbar">
        <a href="{{ route('admin.dashboard') }}" class="brand">
            <div class="brand-mark"><img src="{{ asset('images/logo-sulawesi-tengah.png') }}" alt="Lambang Provinsi Sulawesi Tengah"></div>
            <div>
                <div class="brand-name">SICANTIK</div>
                <div class="brand-subtitle">ESDM SULTENG</div>
            </div>
        </a>

        <div class="admin-label">
            AREA ADMINISTRATOR
        </div>
    </header>

    <main class="page-container">

        {{-- BREADCRUMB --}}
        <nav class="breadcrumb-custom" aria-label="Breadcrumb">
            <a href="{{ route('admin.dashboard') }}">Dashboard</a>
            <span>/</span>
            <span>Monitoring Pengaduan</span>
        </nav>

        {{-- PAGE HEADING --}}
        <section class="page-heading">
            <div class="heading-content">
                <div class="eyebrow">Pusat Monitoring</div>
                <h1>Pengaduan Masyarakat</h1>
                <p>
                    Pantau dan telusuri pengaduan yang disampaikan masyarakat,
                    analisis data pengaduan, serta perkembangan proses penanganannya.
                </p>
            </div>

            <a href="{{ route('admin.dashboard') }}" class="btn-back">
                <span aria-hidden="true">
    <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M19 12H5M12 19l-7-7 7-7"/>
    </svg>
</span> Kembali ke Dashboard
            </a>
        </section>

        {{-- SUMMARY --}}
        <section class="row g-3 mb-2">

            <div class="col-md-4">
                <div class="summary-card">
                    <div class="d-flex justify-content-between align-items-center gap-2">
                        <div>
                            <div class="summary-label">Total Data Pengaduan</div>
                            <div class="summary-number">
                                {{ $pengaduan->total() }}
                            </div>
                            <div class="summary-caption">
                                Seluruh data yang tercatat
                            </div>
                        </div>
                        <div class="summary-icon">
    <svg viewBox="0 0 24 24" width="21" height="21" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <path d="M7 3.5h8l4 4V20H7z"/>
        <path d="M15 3.5V8h4M10 12h6M10 15.5h6"/>
    </svg>
</div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="summary-card">
                    <div class="d-flex justify-content-between align-items-center gap-2">
                        <div>
                            <div class="summary-label">Pengaduan Ditampilkan</div>
                            <div class="summary-number">
                                {{ $pengaduan->count() }}
                            </div>
                            <div class="summary-caption">
                                Data pada halaman ini
                            </div>
                        </div>
                        <div class="summary-icon">
    <svg viewBox="0 0 24 24" width="21" height="21" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <circle cx="10.8" cy="10.8" r="6.3"/>
        <path d="m15.5 15.5 4.2 4.2"/>
    </svg>
</div>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="summary-card">
                    <div class="d-flex justify-content-between align-items-center gap-2">
                        <div>
                            <div class="summary-label">Kategori Tersedia</div>
                            <div class="summary-number">
                                {{ $kategori->count() }}
                            </div>
                            <div class="summary-caption">
                                Jenis kategori pengaduan
                            </div>
                        </div>
                        <div class="summary-icon">
    <svg viewBox="0 0 24 24" width="21" height="21" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <rect x="4" y="4" width="16" height="16" rx="2"/>
        <path d="M8 8h3v3H8zM14 8h2M14 11h2M8 14h3v3H8zM14 14h2M14 17h2"/>
    </svg>
</div>
                    </div>
                </div>
            </div>

        </section>

        {{-- BUSINESS INTELLIGENCE --}}
        <section class="mb-4">

            <div class="bi-heading">
                <div>
                    <div class="eyebrow">Business Intelligence</div>
                    <div class="section-title mb-1">
                        Analisis Data Pengaduan
                    </div>
                    <div class="section-description mb-0">
                        Ringkasan dan visualisasi pengaduan berdasarkan data pada Data Warehouse.
                    </div>
                </div>

                <span class="bi-tag">DATA WAREHOUSE</span>
            </div>

            {{-- KPI DATA WAREHOUSE --}}
            <div class="row g-3 mb-3">

                <div class="col-6 col-lg-3">
                    <div class="bi-kpi-card">
                        <div class="bi-kpi-label">Total Pengaduan</div>
                        <div class="bi-kpi-value">
                            {{ number_format($totalPengaduan ?? 0, 0, ',', '.') }}
                        </div>
                        <div class="bi-kpi-note">
                            Jumlah seluruh fakta pengaduan
                        </div>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="bi-kpi-card">
                        <div class="bi-kpi-label">Pengaduan Baru</div>
                        <div class="bi-kpi-value">
                            {{ number_format($pengaduanBaru ?? 0, 0, ',', '.') }}
                        </div>
                        <div class="bi-kpi-note">
                            Pengaduan yang belum diproses
                        </div>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="bi-kpi-card">
                        <div class="bi-kpi-label">Sedang Diproses</div>
                        <div class="bi-kpi-value">
                            {{ number_format($pengaduanDiproses ?? 0, 0, ',', '.') }}
                        </div>
                        <div class="bi-kpi-note">
                            Pengaduan dalam penanganan
                        </div>
                    </div>
                </div>

                <div class="col-6 col-lg-3">
                    <div class="bi-kpi-card">
                        <div class="bi-kpi-label">Pengaduan Selesai</div>
                        <div class="bi-kpi-value">
                            {{ number_format($pengaduanSelesai ?? 0, 0, ',', '.') }}
                        </div>
                        <div class="bi-kpi-note">
                            Pengaduan yang telah diselesaikan
                        </div>
                    </div>
                </div>

            </div>

            {{-- GRAFIK KATEGORI DAN STATUS --}}
            <div class="row g-3 mb-3">

                <div class="col-lg-6">
                    <div class="content-card h-100 mb-0">
                        <div class="section-title">
                            Pengaduan Berdasarkan Kategori
                        </div>
                        <div class="section-description">
                            Perbandingan jumlah pengaduan pada setiap kategori.
                        </div>

                        <div class="bi-chart-wrap">
                            <canvas id="pengaduanKategoriChart"></canvas>
                            <div id="pengaduanKategoriEmpty" class="bi-empty d-none">
                                Belum ada data kategori untuk ditampilkan.
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="content-card h-100 mb-0">
                        <div class="section-title">
                            Pengaduan Berdasarkan Status
                        </div>
                        <div class="section-description">
                            Komposisi pengaduan menurut status penanganannya.
                        </div>

                        <div class="bi-chart-wrap">
                            <canvas id="pengaduanStatusChart"></canvas>
                            <div id="pengaduanStatusEmpty" class="bi-empty d-none">
                                Belum ada data status untuk ditampilkan.
                            </div>
                        </div>
                    </div>
                </div>

            </div>

            {{-- GRAFIK TREN --}}
            <div class="content-card">
                <div class="section-title">
                    Tren Pengaduan
                </div>
                <div class="section-description">
                    Perkembangan jumlah pengaduan berdasarkan tanggal masuk.
                </div>

                <div class="bi-chart-wrap trend">
                    <canvas id="pengaduanTrendChart"></canvas>
                    <div id="pengaduanTrendEmpty" class="bi-empty d-none">
                        Belum ada data tren pengaduan untuk ditampilkan.
                    </div>
                </div>
            </div>

        </section>

        {{-- FILTER --}}
        <section class="content-card">

            <div class="section-title">
                Pencarian dan Filter
            </div>
            <div class="section-description">
                Gunakan filter untuk menemukan data pengaduan secara lebih spesifik.
            </div>

            <form method="GET" action="{{ route('admin.monitoring.pengaduan') }}">
                <div class="row g-3">

                    <div class="col-lg-4 col-md-6">
                        <label class="form-label">Nomor Pengaduan</label>
                        <input
                            type="text"
                            name="nomor_pengaduan"
                            class="form-control"
                            placeholder="Masukkan nomor pengaduan"
                            value="{{ request('nomor_pengaduan') }}"
                        >
                    </div>

                    <div class="col-lg-2 col-md-6">
                        <label class="form-label">Kategori</label>
                        <select name="kategori" class="form-select">
                            <option value="">Semua Kategori</option>

                            @foreach($kategori as $itemKategori)
                                <option
                                    value="{{ $itemKategori }}"
                                    {{ request('kategori') == $itemKategori ? 'selected' : '' }}
                                >
                                    {{ $itemKategori }}
                                </option>
                            @endforeach
                        </select>
                    </div>

                    <div class="col-lg-2 col-md-6">
                        <label class="form-label">Status</label>
                        <select name="status" class="form-select">
                            <option value="">Semua Status</option>
                            <option value="Baru" {{ request('status') == 'Baru' ? 'selected' : '' }}>
                                Baru
                            </option>
                            <option value="Diproses" {{ request('status') == 'Diproses' ? 'selected' : '' }}>
                                Diproses
                            </option>
                            <option value="Selesai" {{ request('status') == 'Selesai' ? 'selected' : '' }}>
                                Selesai
                            </option>
                        </select>
                    </div>

                    <div class="col-lg-2 col-md-6">
                        <label class="form-label">Tanggal Mulai</label>
                        <input
                            type="date"
                            name="tanggal_mulai"
                            class="form-control"
                            value="{{ request('tanggal_mulai') }}"
                        >
                    </div>

                    <div class="col-lg-2 col-md-6">
                        <label class="form-label">Tanggal Akhir</label>
                        <input
                            type="date"
                            name="tanggal_akhir"
                            class="form-control"
                            value="{{ request('tanggal_akhir') }}"
                        >
                    </div>

                    <div class="col-lg-3 col-md-6">
                        <button type="submit" class="btn-filter">
                            Terapkan Filter
                        </button>
                    </div>

                    <div class="col-lg-2 col-md-6">
                        <a
                            href="{{ route('admin.monitoring.pengaduan') }}"
                            class="btn-reset"
                        >
                            Reset Filter
                        </a>
                    </div>

                </div>
            </form>

        </section>

        {{-- TABEL PENGADUAN --}}
        <section class="content-card">

            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
                <div>
                    <div class="section-title">
                        Daftar Pengaduan
                    </div>
                    <div class="section-description mb-0">
                        Informasi pengaduan masyarakat yang masuk ke sistem.
                    </div>
                </div>

                <div class="result-info">
                    Menampilkan {{ $pengaduan->firstItem() ?? 0 }}
                    - {{ $pengaduan->lastItem() ?? 0 }}
                    dari {{ $pengaduan->total() }} data
                </div>
            </div>

            <div class="table-responsive">
                <table class="table">

                    <thead>
                        <tr>
                            <th>No.</th>
                            <th>Nomor Pengaduan</th>
                            <th>Nama Pelapor</th>
                            <th>Kategori</th>
                            <th>Judul Pengaduan</th>
                            <th>Status</th>
                            <th>Tanggal Masuk</th>
                        </tr>
                    </thead>

                    <tbody>

                        @forelse($pengaduan as $loopIndex => $item)

                            <tr>
                                <td class="number-cell">
                                    {{ $pengaduan->firstItem() + $loop->index }}
                                </td>

                                <td>
                                    <span class="complaint-number">
                                        {{ $item->nomor_pengaduan }}
                                    </span>
                                </td>

                                <td class="name-cell">
                                    {{ $item->nama_lengkap }}
                                </td>

                                <td class="category-cell">
                                    {{ $item->kategori }}
                                </td>

                                <td>
                                    {{ $item->judul }}
                                </td>

                                <td>
                                    @if($item->status === 'Baru')
                                        <span class="status-badge status-baru">
                                            Baru
                                        </span>
                                    @elseif($item->status === 'Diproses')
                                        <span class="status-badge status-diproses">
                                            Diproses
                                        </span>
                                    @elseif($item->status === 'Selesai')
                                        <span class="status-badge status-selesai">
                                            Selesai
                                        </span>
                                    @else
                                        <span class="status-badge status-default">
                                            {{ $item->status }}
                                        </span>
                                    @endif
                                </td>

                                <td>
                                    {{ $item->created_at->format('d/m/Y H:i') }}
                                </td>
                            </tr>

                        @empty

                            <tr>
                                <td colspan="7" class="empty-state">
                                    <span class="empty-icon">â–¤</span>
                                    <strong>Belum Ada Data Pengaduan</strong>
                                    Belum terdapat pengaduan yang sesuai dengan pencarian.
                                </td>
                            </tr>

                        @endforelse

                    </tbody>
                </table>
            </div>

            {{-- PAGINATION --}}
            @if($pengaduan->hasPages())
                <div class="pagination-wrapper">
                    {{ $pengaduan->links() }}
                </div>
            @endif

        </section>

        <footer class="footer-note">
            SICANTIK ESDM &copy; {{ date('Y') }} â€” Sistem Informasi Pelayanan ESDM
        </footer>

    </main>

    {{-- CHART.JS --}}
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <script>
        document.addEventListener('DOMContentLoaded', function () {

            const kategoriRaw = @json($pengaduanPerKategori ?? []);
            const statusRaw = @json($pengaduanPerStatus ?? []);
            const trenRaw = @json($trenPengaduan ?? []);

            const getNumber = item => Number(
                item.total_pengaduan ??
                item.jumlah_pengaduan ??
                item.total ??
                item.jumlah ??
                item.count ??
                0
            );

            const kategoriLabels = kategoriRaw.map(item =>
                item.nama_kategori ??
                item.kategori ??
                item.label ??
                'Tidak diketahui'
            );

            const kategoriValues = kategoriRaw.map(getNumber);

            const statusLabels = statusRaw.map(item =>
                item.nama_status ??
                item.status ??
                item.label ??
                'Tidak diketahui'
            );

            const statusValues = statusRaw.map(getNumber);

            const trenLabels = trenRaw.map(item => {
                const value =
                    item.tanggal ??
                    item.tanggal_pengaduan ??
                    item.tanggal_masuk ??
                    item.date ??
                    '';

                if (!value) {
                    return 'Tidak diketahui';
                }

                const date = new Date(value);

                return Number.isNaN(date.getTime())
                    ? String(value)
                    : date.toLocaleDateString('id-ID', {
                        day: '2-digit',
                        month: 'short',
                        year: 'numeric'
                    });
            });

            const trenValues = trenRaw.map(getNumber);

            function showEmpty(canvasId, emptyId) {
                document.getElementById(canvasId).classList.add('d-none');
                document.getElementById(emptyId).classList.remove('d-none');
            }

            if (typeof Chart === 'undefined') {
                document.querySelectorAll('.bi-chart-wrap canvas')
                    .forEach(element => element.classList.add('d-none'));

                document.querySelectorAll('.bi-empty')
                    .forEach(element => {
                        element.textContent =
                            'Pustaka grafik tidak dapat dimuat. Periksa koneksi internet.';
                        element.classList.remove('d-none');
                    });

                return;
            }

            // GRAFIK BERDASARKAN KATEGORI
            if (kategoriValues.some(value => value > 0)) {

                new Chart(
                    document.getElementById('pengaduanKategoriChart'),
                    {
                        type: 'bar',
                        data: {
                            labels: kategoriLabels,
                            datasets: [{
                                label: 'Jumlah Pengaduan',
                                data: kategoriValues,
                                backgroundColor: '#C66B32',
                                borderRadius: 7,
                                maxBarThickness: 48
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            plugins: {
                                legend: {
                                    display: false
                                }
                            },
                            scales: {
                                y: {
                                    beginAtZero: true,
                                    ticks: {
                                        precision: 0
                                    }
                                },
                                x: {
                                    grid: {
                                        display: false
                                    }
                                }
                            }
                        }
                    }
                );

            } else {
                showEmpty(
                    'pengaduanKategoriChart',
                    'pengaduanKategoriEmpty'
                );
            }

            // GRAFIK BERDASARKAN STATUS
            if (statusValues.some(value => value > 0)) {

                new Chart(
                    document.getElementById('pengaduanStatusChart'),
                    {
                        type: 'doughnut',
                        data: {
                            labels: statusLabels,
                            datasets: [{
                                data: statusValues,
                                backgroundColor: [
                                    '#3566A8',
                                    '#D69A36',
                                    '#39845D',
                                    '#858B91'
                                ],
                                borderWidth: 2,
                                borderColor: '#FFFFFF'
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            plugins: {
                                legend: {
                                    position: 'bottom',
                                    labels: {
                                        usePointStyle: true,
                                        padding: 18,
                                        font: {
                                            size: 11
                                        }
                                    }
                                }
                            }
                        }
                    }
                );

            } else {
                showEmpty(
                    'pengaduanStatusChart',
                    'pengaduanStatusEmpty'
                );
            }

            // GRAFIK TREN PENGADUAN
            if (trenValues.some(value => value > 0)) {

                new Chart(
                    document.getElementById('pengaduanTrendChart'),
                    {
                        type: 'line',
                        data: {
                            labels: trenLabels,
                            datasets: [{
                                label: 'Jumlah Pengaduan',
                                data: trenValues,
                                borderColor: '#C66B32',
                                backgroundColor: 'rgba(198,107,50,.13)',
                                fill: true,
                                tension: .3,
                                pointRadius: 4,
                                pointHoverRadius: 6
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            plugins: {
                                legend: {
                                    display: false
                                }
                            },
                            scales: {
                                y: {
                                    beginAtZero: true,
                                    ticks: {
                                        precision: 0
                                    }
                                },
                                x: {
                                    grid: {
                                        display: false
                                    }
                                }
                            }
                        }
                    }
                );

            } else {
                showEmpty(
                    'pengaduanTrendChart',
                    'pengaduanTrendEmpty'
                );
            }

        });
    </script>

</body>
</html>
