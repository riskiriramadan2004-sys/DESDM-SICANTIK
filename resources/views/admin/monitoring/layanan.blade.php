<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monitoring Layanan Online | SICANTIK</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --charcoal: #292F36;
            --copper: #C66B32;
            --white: #FFFFFF;
            --offwhite: #F5F5F3;
            --muted: #7B828A;
            --border: #E8E7E3;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: var(--offwhite);
            color: var(--charcoal);
            font-family: 'DM Sans', sans-serif;
        }

        .top-header {
            position: relative;
            isolation: isolate;
            overflow: hidden;
            background: radial-gradient(circle at 82% 18%, rgba(198,107,50,.22), transparent 25%),
                        radial-gradient(circle at 95% 100%, rgba(93,145,130,.18), transparent 28%),
                        var(--charcoal);
            color: white;
            padding: 42px 5%;
            border-bottom: 4px solid var(--copper);
        }
        .top-header::after {
            content: "";
            position: absolute;
            z-index: -1;
            width: 420px;
            height: 260px;
            right: 2%;
            top: -28px;
            opacity: .20;
            pointer-events: none;
            background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 520 320' fill='none'%3E%3Ccircle cx='365' cy='155' r='118' stroke='%23FFFFFF' stroke-width='1.5' stroke-dasharray='5 9'/%3E%3Ccircle cx='365' cy='155' r='82' stroke='%23E9A477' stroke-width='2'/%3E%3Cpath d='M220 250h250M250 250V155l55-42 55 42v95M360 250V115l48-36 48 36v135' stroke='%23FFFFFF' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/%3E%3Cpath d='M282 177h46v73h-46zM382 151h48v99h-48z' stroke='%23E9A477' stroke-width='3'/%3E%3Cpath d='M95 90l12 24 27 4-20 18 5 27-24-13-24 13 5-27-20-18 27-4 12-24z' stroke='%23E9A477' stroke-width='2'/%3E%3C/svg%3E") center/contain no-repeat;
        }
        .header-content { position: relative; z-index: 1; }

        .header-content {
            max-width: 1450px;
            margin: auto;
        }

        .header-label {
            color: #E9A477;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .top-header h1 {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            margin: 0;
        }

        .top-header p {
            color: #D1D5D8;
            margin: 8px 0 0;
            font-size: 14px;
        }

        .page-container {
            max-width: 1450px;
            width: 90%;
            margin: 30px auto 60px;
        }

        .back-button {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--charcoal);
            text-decoration: none;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 25px;
            transition: .2s;
        }

        .back-button:hover {
            color: var(--copper);
        }

        .page-heading {
            margin-bottom: 25px;
        }

        .page-heading h2 {
            font-family: 'Playfair Display', serif;
            font-size: 27px;
            margin: 0 0 7px;
        }

        .page-heading p {
            color: var(--muted);
            font-size: 14px;
            margin: 0;
        }

        /* SUMMARY */

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            margin-bottom: 25px;
        }

        .summary-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 13px;
            padding: 22px;
            position: relative;
            overflow: hidden;
        }

        .summary-card::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: var(--copper);
        }

        .summary-title {
            color: var(--muted);
            font-size: 13px;
            font-weight: 600;
        }

        .summary-number {
            font-size: 29px;
            font-weight: 800;
            margin-top: 8px;
            color: var(--charcoal);
        }

        .summary-description {
            color: var(--muted);
            font-size: 12px;
            margin-top: 4px;
        }


        /* BUSINESS INTELLIGENCE - GLASSMORPHISM */
        .bi-section { margin: 30px 0 26px; }
        .bi-heading { display:flex; align-items:flex-end; justify-content:space-between; gap:16px; flex-wrap:wrap; margin-bottom:18px; }
        .bi-eyebrow { color:var(--copper); font-size:10px; font-weight:800; letter-spacing:1.8px; text-transform:uppercase; margin-bottom:7px; }
        .bi-heading h3 { margin:0; font-size:22px; font-weight:800; color:var(--charcoal); display:flex; align-items:center; gap:10px; }
        .section-icon { display:inline-grid; place-items:center; width:34px; height:34px; flex:0 0 34px; border-radius:11px; color:var(--copper); background:rgba(198,107,50,.10); }
        .section-icon svg { width:18px; height:18px; stroke:currentColor; fill:none; stroke-width:1.8; stroke-linecap:round; stroke-linejoin:round; }
        .heading-icon { display:inline-flex; align-items:center; gap:9px; }
        .heading-icon svg { width:18px; height:18px; color:var(--copper); stroke:currentColor; fill:none; stroke-width:1.8; stroke-linecap:round; stroke-linejoin:round; vertical-align:middle; }
        .filter-group label { display:flex; align-items:center; gap:7px; }
        .filter-group label svg { width:15px; height:15px; color:var(--copper); stroke:currentColor; fill:none; stroke-width:1.8; stroke-linecap:round; stroke-linejoin:round; }
        .content-card { transition: box-shadow .25s ease, transform .25s ease; }
        .content-card:hover { box-shadow:0 12px 30px rgba(41,47,54,.06); }
        .bi-heading p { margin:6px 0 0; color:var(--muted); font-size:12px; }
        .bi-live { display:inline-flex; align-items:center; gap:8px; padding:8px 12px; border:1px solid rgba(67,139,105,.18); border-radius:30px; background:rgba(226,244,234,.72); color:#347653; font-size:11px; font-weight:700; }
        .bi-live-dot { width:7px; height:7px; border-radius:50%; background:#43A875; box-shadow:0 0 0 4px rgba(67,168,117,.13); }
        .bi-kpi-grid { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:15px; margin-bottom:18px; }
        .bi-kpi-card { position:relative; isolation:isolate; overflow:hidden; min-height:148px; padding:20px; border:1px solid rgba(255,255,255,.82); border-radius:18px; background:linear-gradient(135deg,rgba(255,255,255,.88),rgba(255,255,255,.56)); box-shadow:0 12px 32px rgba(41,47,54,.055), inset 0 1px 0 rgba(255,255,255,.9); backdrop-filter:blur(14px); -webkit-backdrop-filter:blur(14px); }
        .bi-kpi-card::after { content:""; position:absolute; z-index:-1; width:115px; height:115px; right:-38px; bottom:-48px; border-radius:50%; background:var(--glow,rgba(198,107,50,.13)); }
        .bi-kpi-top { display:flex; align-items:center; justify-content:space-between; gap:10px; }
        .bi-kpi-label { color:#737B83; font-size:12px; font-weight:700; }
        .bi-icon { display:grid; place-items:center; width:38px; height:38px; flex:0 0 38px; border-radius:12px; background:var(--icon-bg,rgba(198,107,50,.12)); color:var(--icon-color,var(--copper)); }
        .bi-icon svg { width:19px; height:19px; stroke:currentColor; fill:none; stroke-width:1.8; stroke-linecap:round; stroke-linejoin:round; }
        .bi-kpi-value { margin-top:13px; color:var(--charcoal); font-size:31px; line-height:1; font-weight:800; letter-spacing:-1px; }
        .bi-kpi-note { margin-top:9px; color:#899098; font-size:10px; }
        .bi-chart-grid { display:grid; grid-template-columns:1.25fr .75fr; gap:16px; }
        .bi-chart-card-wide { grid-column:1 / -1; }
        .bi-chart-card { min-width:0; padding:21px; border:1px solid rgba(255,255,255,.86); border-radius:18px; background:linear-gradient(145deg,rgba(255,255,255,.9),rgba(255,255,255,.62)); box-shadow:0 12px 32px rgba(41,47,54,.05); backdrop-filter:blur(14px); -webkit-backdrop-filter:blur(14px); }
        .bi-chart-title { margin:0; color:var(--charcoal); font-size:14px; font-weight:800; }
        .bi-chart-subtitle { margin:5px 0 17px; color:#899098; font-size:11px; }
        .bi-chart-wrap { position:relative; width:100%; height:260px; }
        .bi-insight { display:flex; gap:12px; align-items:flex-start; margin-top:16px; padding:14px 16px; border:1px solid rgba(198,107,50,.14); border-radius:14px; background:linear-gradient(100deg,rgba(255,244,235,.82),rgba(255,255,255,.72)); color:#626A72; font-size:12px; line-height:1.65; }
        .bi-insight-icon { flex:0 0 auto; font-size:17px; }
        .bi-insight strong { color:var(--charcoal); }
        @media(max-width:1050px) { .bi-kpi-grid { grid-template-columns:repeat(2,minmax(0,1fr)); } .bi-chart-grid { grid-template-columns:1fr; } }
        @media(max-width:600px) { .top-header::after { right:-150px; opacity:.13; } .bi-kpi-grid { grid-template-columns:1fr 1fr; gap:10px; } .bi-kpi-card { min-height:135px; padding:15px; } .bi-kpi-value { font-size:26px; } .bi-kpi-label { font-size:11px; } .bi-chart-card { padding:16px; } .bi-chart-wrap { height:235px; } .bi-heading h3 { font-size:19px; } }
        @media(max-width:380px) { .bi-kpi-grid { grid-template-columns:1fr; } }

        /* CONTENT */

        .content-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 25px;
            margin-bottom: 22px;
            box-shadow: 0 5px 20px rgba(41, 47, 54, .035);
        }

        .card-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 22px;
            flex-wrap: wrap;
        }

        .card-heading h3 {
            font-size: 17px;
            font-weight: 800;
            margin: 0;
        }

        .card-heading p {
            font-size: 12px;
            color: var(--muted);
            margin: 5px 0 0;
        }

        .result-count {
            color: var(--copper);
            background: #FFF2E9;
            padding: 8px 13px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
        }

        /* FILTER */

        .filter-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 17px;
        }

        .filter-group label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 8px;
        }

        .filter-control {
            width: 100%;
            min-height: 43px;
            padding: 10px 12px;
            border: 1px solid #DCDDD9;
            border-radius: 8px;
            background: white;
            color: var(--charcoal);
            font-family: inherit;
            font-size: 13px;
            outline: none;
            transition: .2s;
        }

        .filter-control:focus {
            border-color: var(--copper);
            box-shadow: 0 0 0 3px rgba(198, 107, 50, .10);
        }

        .filter-control.is-invalid {
            border-color: #C64242;
            box-shadow: 0 0 0 3px rgba(198, 66, 66, .08);
        }

        .field-error {
            display: block;
            margin-top: 6px;
            color: #B42318;
            font-size: 11px;
            line-height: 1.45;
        }

        .validation-alert {
            margin-bottom: 18px;
            padding: 13px 16px;
            border: 1px solid #F1B8B5;
            border-radius: 10px;
            background: #FFF1F0;
            color: #912018;
            font-size: 13px;
            line-height: 1.6;
        }

        .validation-alert ul {
            margin: 6px 0 0;
            padding-left: 20px;
        }

        .filter-actions {
            display: flex;
            gap: 10px;
            margin-top: 20px;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 11px 19px;
            border-radius: 8px;
            text-decoration: none;
            border: none;
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: .2s;
        }

        .btn-primary {
            background: var(--copper);
            color: white;
        }

        .btn-primary:hover {
            background: #A95425;
        }

        .btn-reset {
            background: #F0F0ED;
            color: var(--charcoal);
        }

        .btn-reset:hover {
            background: #E5E4DF;
        }

        /* TABLE */

        .table-wrapper {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 1050px;
            border-collapse: collapse;
        }

        thead th {
            background: #F6F3EF;
            color: #555D65;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: .5px;
            padding: 15px 13px;
            text-align: left;
            white-space: nowrap;
            border-bottom: 1px solid var(--border);
        }

        tbody td {
            padding: 15px 13px;
            font-size: 13px;
            border-bottom: 1px solid #EEEEEB;
            vertical-align: middle;
        }

        tbody tr {
            transition: .2s;
        }

        tbody tr:hover {
            background: #FCFAF7;
        }

        .number {
            color: var(--muted);
            font-weight: 700;
        }

        .application-number {
            color: var(--copper);
            font-weight: 800;
        }

        .applicant-name {
            font-weight: 700;
            color: var(--charcoal);
        }

        .service-name {
            font-weight: 600;
        }

        .sub-text {
            display: block;
            color: var(--muted);
            font-size: 11px;
            margin-top: 4px;
        }

        /* STATUS */

        .status {
            display: inline-flex;
            align-items: center;
            padding: 6px 11px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 800;
            white-space: nowrap;
        }

        .status-menunggu {
            background: #FFF3D9;
            color: #93630A;
        }

        .status-diproses {
            background: #E8EFFB;
            color: #355B98;
        }

        .status-diverifikasi {
            background: #E1F4F4;
            color: #247777;
        }

        .status-disetujui,
        .status-selesai {
            background: #E3F2E7;
            color: #347348;
        }

        .status-ditolak {
            background: #FBE7E6;
            color: #A6423D;
        }

        .status-default {
            background: #EEEEEB;
            color: #555D65;
        }

        .btn-detail {
            background: var(--charcoal);
            color: white;
            padding: 8px 12px;
            border-radius: 7px;
            font-size: 11px;
            white-space: nowrap;
        }

        .btn-detail:hover {
            background: var(--copper);
            color: white;
        }

        /* EMPTY */

        .empty-state {
            text-align: center;
            padding: 55px 20px;
        }

        .empty-icon {
            font-size: 38px;
            margin-bottom: 12px;
        }

        .empty-state h4 {
            font-family: 'Playfair Display', serif;
            font-size: 20px;
            margin-bottom: 7px;
        }

        .empty-state p {
            color: var(--muted);
            font-size: 13px;
        }

        /* PAGINATION */

        .pagination-wrapper {
            margin-top: 22px;
        }

        .pagination {
            display: flex;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 5px;
        }

        .pagination svg {
            width: 16px;
            height: 16px;
        }

        .pagination nav {
            display: flex;
            justify-content: flex-end;
        }

        .pagination a,
        .pagination span {
            font-size: 12px;
        }

        @media (max-width: 900px) {
            .filter-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {
            .top-header {
                padding: 27px 6%;
            }

            .top-header h1 {
                font-size: 25px;
            }

            .page-container {
                width: 92%;
                margin-top: 22px;
            }

            .page-heading h2 {
                font-size: 23px;
            }

            .summary-grid {
                grid-template-columns: 1fr;
            }

            .filter-grid {
                grid-template-columns: 1fr;
            }

            .content-card {
                padding: 18px 15px;
            }

            .filter-actions .btn {
                flex: 1;
            }
        }
    </style>
</head>

<body>

    <header class="top-header">
        <div class="header-content">
            <div class="header-label">SICANTIK · ADMINISTRATOR</div>
            <h1>Monitoring Layanan Online</h1>
            <p><span class="heading-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19V5M4 19h17"/><path d="m7 15 4-4 3 2 6-7"/><path d="M16 6h4v4"/></svg>Pemantauan seluruh pengajuan layanan online masyarakat.</span></p>
        </div>
    </header>

    <main class="page-container">

        <a href="{{ route('admin.dashboard') }}" class="back-button">
            ← Kembali ke Dashboard
        </a>

        <div class="page-heading">
            <h2>Data Pengajuan Layanan</h2>
            <p>Kelola dan pantau perkembangan pengajuan layanan masyarakat.</p>
        </div>

        {{-- RINGKASAN MONITORING --}}
        <section class="summary-grid">
            <div class="summary-card">
                <div class="summary-title">Total Hasil Pengajuan</div>
                <div class="summary-number">{{ $pengajuan->total() }}</div>
                <div class="summary-description">Data sesuai pencarian dan filter yang digunakan</div>
            </div>
            <div class="summary-card">
                <div class="summary-title">Data pada Halaman Ini</div>
                <div class="summary-number">{{ $pengajuan->count() }}</div>
                <div class="summary-description">Jumlah pengajuan yang sedang ditampilkan</div>
            </div>
        </section>

        {{-- DASHBOARD BUSINESS INTELLIGENCE --}}
        <section class="bi-section">
            <div class="bi-heading">
                <div>
                    <div class="bi-eyebrow">Business Intelligence · Data Warehouse</div>
                    <h3><span class="section-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="8" height="8" rx="2"/><rect x="13" y="3" width="8" height="5" rx="2"/><rect x="13" y="10" width="8" height="11" rx="2"/><rect x="3" y="13" width="8" height="8" rx="2"/></svg></span>Ringkasan Layanan Online</h3>
                    <p>Gambaran data layanan dan pengajuan berdasarkan hasil proses ETL.</p>
                </div>
                <span class="bi-live"><span class="bi-live-dot"></span> Data Warehouse</span>
            </div>

            <div class="bi-kpi-grid">
                <article class="bi-kpi-card" style="--glow:rgba(198,107,50,.16);--icon-bg:rgba(198,107,50,.12);--icon-color:#B9612D">
                    <div class="bi-kpi-top"><span class="bi-kpi-label">Total Layanan</span><span class="bi-icon"><svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="16" rx="2"/><path d="M8 8h8M8 12h8M8 16h4"/></svg></span></div>
                    <div class="bi-kpi-value">{{ number_format($totalLayanan, 0, ',', '.') }}</div>
                    <div class="bi-kpi-note">Seluruh layanan terdaftar</div>
                </article>
                <article class="bi-kpi-card" style="--glow:rgba(52,142,101,.15);--icon-bg:rgba(52,142,101,.11);--icon-color:#348E65">
                    <div class="bi-kpi-top"><span class="bi-kpi-label">Layanan Aktif</span><span class="bi-icon"><svg viewBox="0 0 24 24"><path d="M5 12.5 9.5 17 19 7.5"/><circle cx="12" cy="12" r="9"/></svg></span></div>
                    <div class="bi-kpi-value">{{ number_format($layananAktif, 0, ',', '.') }}</div>
                    <div class="bi-kpi-note">Layanan dengan status aktif</div>
                </article>
                <article class="bi-kpi-card" style="--glow:rgba(72,119,190,.15);--icon-bg:rgba(72,119,190,.11);--icon-color:#4877BE">
                    <div class="bi-kpi-top"><span class="bi-kpi-label">Total Pengajuan</span><span class="bi-icon"><svg viewBox="0 0 24 24"><path d="M8 4h8l4 4v12H4V4z"/><path d="M8 4v5h8V4M8 14h8M8 17h5"/></svg></span></div>
                    <div class="bi-kpi-value">{{ number_format($totalPengajuan, 0, ',', '.') }}</div>
                    <div class="bi-kpi-note">Akumulasi pengajuan dalam warehouse</div>
                </article>
                <article class="bi-kpi-card" style="--glow:rgba(196,151,54,.16);--icon-bg:rgba(196,151,54,.13);--icon-color:#A47A20">
                    <div class="bi-kpi-top"><span class="bi-kpi-label">Menunggu Verifikasi</span><span class="bi-icon"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg></span></div>
                    <div class="bi-kpi-value">{{ number_format($menungguVerifikasi, 0, ',', '.') }}</div>
                    <div class="bi-kpi-note">Pengajuan berstatus Menunggu Verifikasi</div>
                </article>
            </div>

            <div class="bi-chart-grid">
                <article class="bi-chart-card">
                    <h4 class="bi-chart-title"><span class="heading-icon"><svg viewBox="0 0 24 24"><path d="M4 19V5M4 19h17"/><rect x="7" y="11" width="3" height="5" rx="1"/><rect x="13" y="7" width="3" height="9" rx="1"/><rect x="19" y="4" width="3" height="12" rx="1"/></svg>Pengajuan per Layanan</span></h4>
                    <p class="bi-chart-subtitle">Perbandingan jumlah pengajuan pada setiap jenis layanan.</p>
                    <div class="bi-chart-wrap"><canvas id="chartLayanan" role="img" aria-label="Grafik jumlah pengajuan per layanan" data-labels="{{ json_encode($pengajuanPerLayanan->pluck('nama_layanan')->values()) }}" data-values="{{ json_encode($pengajuanPerLayanan->pluck('total_pengajuan')->map(fn($value) => (int) $value)->values()) }}"></canvas></div>
                </article>
                <article class="bi-chart-card">
                    <h4 class="bi-chart-title"><span class="heading-icon"><svg viewBox="0 0 24 24"><path d="M12 3v9h9"/><path d="M19.1 7A9 9 0 1 0 21 12h-9V3a9 9 0 0 1 7.1 4z"/></svg>Komposisi Status Pengajuan</span></h4>
                    <p class="bi-chart-subtitle">Distribusi pengajuan berdasarkan status terakhir.</p>
                    <div class="bi-chart-wrap"><canvas id="chartStatus" role="img" aria-label="Grafik komposisi status pengajuan" data-labels="{{ json_encode($pengajuanPerStatus->pluck('nama_status')->values()) }}" data-values="{{ json_encode($pengajuanPerStatus->pluck('total_pengajuan')->map(fn($value) => (int) $value)->values()) }}"></canvas></div>
                </article>

                <article class="bi-chart-card bi-chart-card-wide">
                    <h4 class="bi-chart-title"><span class="heading-icon"><svg viewBox="0 0 24 24"><path d="M4 19V5M4 19h17"/><path d="m7 15 4-5 3 3 6-8"/></svg>Tren Pengajuan per Tanggal</span></h4>
                    <p class="bi-chart-subtitle">Jumlah pengajuan yang tercatat pada setiap tanggal berdasarkan Data Warehouse.</p>
                    <div class="bi-chart-wrap"><canvas id="chartTren" role="img" aria-label="Grafik tren jumlah pengajuan per tanggal" data-labels="{{ json_encode($trenPengajuan->pluck('tanggal')->values()) }}" data-values="{{ json_encode($trenPengajuan->pluck('total_pengajuan')->map(fn($value) => (int) $value)->values()) }}"></canvas></div>
                </article>
                <article class="bi-chart-card">
                    <h4 class="bi-chart-title"><span class="heading-icon"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 3v9h9"/></svg>Proporsi Pengajuan per Layanan</span></h4>
                    <p class="bi-chart-subtitle">Persentase kontribusi setiap jenis layanan terhadap seluruh pengajuan.</p>
                    <div class="bi-chart-wrap"><canvas id="chartProporsi" role="img" aria-label="Grafik pie proporsi pengajuan per layanan" data-labels="{{ json_encode($pengajuanPerLayanan->pluck('nama_layanan')->values()) }}" data-values="{{ json_encode($pengajuanPerLayanan->pluck('total_pengajuan')->map(fn($value) => (int) $value)->values()) }}"></canvas></div>
                </article>
            </div>

            <div class="bi-insight">
                <span class="bi-insight-icon">¦</span>
                <div><strong>Catatan analisis:</strong>
                    @if($totalPengajuan > 0)
                        Saat ini terdapat {{ number_format($totalPengajuan, 0, ',', '.') }} pengajuan pada Data Warehouse. Data masih terbatas, sehingga pola tren dan kesimpulan jangka panjang belum dapat ditarik secara andal.
                    @else
                        Belum terdapat pengajuan pada Data Warehouse. Grafik akan menampilkan data setelah proses ETL dijalankan dan pengajuan tersedia.
                    @endif
                </div>
            </div>
        </section>

        {{-- FILTER --}}
        <section class="content-card">
            <div class="card-heading">
                <div>
                    <h3 class="heading-icon"><svg viewBox="0 0 24 24"><path d="M4 5h16l-6.5 7.5V19l-3 1v-7.5L4 5z"/></svg>Filter dan Pencarian</h3>
                    <p>Gunakan filter untuk menemukan data pengajuan tertentu.</p>
                </div>
            </div>

            @if ($errors->any())
                <div class="validation-alert" role="alert">
                    <strong>Filter belum dapat diproses.</strong>
                    <ul>
                        @foreach ($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            <form action="{{ route('admin.monitoring.layanan') }}" method="GET">

                <div class="filter-grid">

                    <div class="filter-group">
                        <label for="nomor_pengajuan"><svg viewBox="0 0 24 24"><path d="M8 4h8l4 4v12H4V4zM8 4v5h8V4M8 14h8"/></svg>Nomor Pengajuan</label>
                        <input
                            type="text"
                            id="nomor_pengajuan"
                            name="nomor_pengajuan"
                            class="filter-control"
                            placeholder="Masukkan nomor pengajuan"
                            value="{{ old('nomor_pengajuan', request('nomor_pengajuan')) }}"
                        >
                    </div>

                    <div class="filter-group">
                        <label for="layanan_id"><svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="16" rx="2"/><path d="M8 8h8M8 12h8M8 16h4"/></svg>Jenis Layanan</label>
                        <select id="layanan_id" name="layanan_id" class="filter-control">
                            <option value="">Semua Layanan</option>
                            @foreach($layanan as $itemLayanan)
                                <option
                                    value="{{ $itemLayanan->id }}"
                                    {{ old('layanan_id', request('layanan_id')) == $itemLayanan->id ? 'selected' : '' }}
                                >
                                    {{ $itemLayanan->nama }}
                                </option>
                            @endforeach
                        </select>
                    </div>

                    <div class="filter-group">
                        <label for="status"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m8 12 2.5 2.5L16 9"/></svg>Status Pengajuan</label>
                        <select id="status" name="status" class="filter-control">
                            <option value="">Semua Status</option>
                            <option value="Menunggu Verifikasi" {{ old('status', request('status')) == 'Menunggu Verifikasi' ? 'selected' : '' }}>Menunggu Verifikasi</option>
                            <option value="Diverifikasi" {{ old('status', request('status')) == 'Diverifikasi' ? 'selected' : '' }}>Diverifikasi</option>
                            <option value="Disetujui" {{ old('status', request('status')) == 'Disetujui' ? 'selected' : '' }}>Disetujui</option>
                            <option value="Ditolak" {{ old('status', request('status')) == 'Ditolak' ? 'selected' : '' }}>Ditolak</option>
                        </select>
                    </div>

                    <div class="filter-group">
                        <label for="tanggal_mulai"><svg viewBox="0 0 24 24"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>Tanggal Mulai</label>
                        <input
                            type="date"
                            id="tanggal_mulai"
                            name="tanggal_mulai"
                            class="filter-control @error('tanggal_mulai') is-invalid @enderror"
                            value="{{ old('tanggal_mulai', request('tanggal_mulai')) }}"
                            max="{{ old('tanggal_akhir', request('tanggal_akhir')) ?: '' }}"
                        >
                        @error('tanggal_mulai')
                            <small class="field-error">{{ $message }}</small>
                        @enderror
                    </div>

                    <div class="filter-group">
                        <label for="tanggal_akhir"><svg viewBox="0 0 24 24"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 10h18"/></svg>Tanggal Akhir</label>
                        <input
                            type="date"
                            id="tanggal_akhir"
                            name="tanggal_akhir"
                            class="filter-control @error('tanggal_akhir') is-invalid @enderror"
                            value="{{ old('tanggal_akhir', request('tanggal_akhir')) }}"
                            min="{{ old('tanggal_mulai', request('tanggal_mulai')) ?: '' }}"
                        >
                        @error('tanggal_akhir')
                            <small class="field-error">{{ $message }}</small>
                        @enderror
                    </div>

                </div>

                <div class="filter-actions">
                    <button type="submit" class="btn btn-primary">
                        Cari Pengajuan
                    </button>

                    <a href="{{ route('admin.monitoring.layanan') }}" class="btn btn-reset">
                        Reset Filter
                    </a>
                </div>

            </form>
        </section>

        {{-- TABEL DATA --}}
        <section class="content-card">

            <div class="card-heading">
                <div>
                    <h3 class="heading-icon"><svg viewBox="0 0 24 24"><path d="M8 5h12M8 12h12M8 19h12M3 5h.01M3 12h.01M3 19h.01"/></svg>Daftar Pengajuan Layanan</h3>
                    <p>Informasi pengajuan layanan online masyarakat.</p>
                </div>

                <span class="result-count">
                    {{ $pengajuan->total() }} Data
                </span>
            </div>

            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>No.</th>
                            <th>Nomor Pengajuan</th>
                            <th>Nama Pemohon</th>
                            <th>Jenis Layanan</th>
                            <th>Nomor HP</th>
                            <th>Status</th>
                            <th>Tanggal Pengajuan</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>

                    <tbody>
                        @forelse($pengajuan as $index => $item)
                            @php
                                $statusClass = \Illuminate\Support\Str::slug($item->status ?? 'default');
                            @endphp

                            <tr>
                                <td class="number">
                                    {{ $pengajuan->firstItem() + $index }}
                                </td>

                                <td>
                                    <span class="application-number">
                                        {{ $item->nomor_pengajuan }}
                                    </span>
                                </td>

                                <td>
                                    <span class="applicant-name">
                                        {{ $item->nama_lengkap }}
                                    </span>
                                </td>

                                <td>
                                    <span class="service-name">
                                        {{ $item->layanan->nama ?? 'Layanan tidak tersedia' }}
                                    </span>
                                </td>

                                <td>{{ $item->nomor_hp ?: '-' }}</td>

                                <td>
                                    <span class="status status-{{ $statusClass }}">
                                        {{ $item->status ?: 'Belum ada status' }}
                                    </span>
                                </td>

                                <td>
                                    {{ $item->created_at ? $item->created_at->format('d/m/Y') : '-' }}
                                    <span class="sub-text">
                                        {{ $item->created_at ? $item->created_at->format('H:i') . ' WIB' : '' }}
                                    </span>
                                </td>

                                <td>
                                    <a
                                        href="{{ route('admin.pengajuan-layanan.show', $item->id) }}"
                                        class="btn btn-detail"
                                    >
                                        Lihat Detail
                                    </a>
                                </td>
                            </tr>

                        @empty
                            <tr>
                                <td colspan="8">
                                    <div class="empty-state">
                                        <div class="empty-icon"></div>
                                        <h4>Belum Ada Data Pengajuan</h4>
                                        <p>
                                            Data pengajuan layanan tidak ditemukan.
                                            Silakan ubah kata kunci atau filter pencarian.
                                        </p>
                                    </div>
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="pagination-wrapper">
                {{ $pengajuan->links() }}
            </div>

        </section>

    </main>


    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            // Validasi rentang tanggal pada filter monitoring.
            const filterForm = document.querySelector('form[method="GET"]');
            const tanggalMulai = document.getElementById('tanggal_mulai');
            const tanggalAkhir = document.getElementById('tanggal_akhir');

            function sinkronkanBatasTanggal() {
                if (!tanggalMulai || !tanggalAkhir) return;

                tanggalAkhir.min = tanggalMulai.value || '';

                if (tanggalMulai.value && tanggalAkhir.value &&
                    tanggalAkhir.value < tanggalMulai.value) {
                    tanggalAkhir.setCustomValidity('Tanggal akhir tidak boleh lebih awal daripada tanggal mulai.');
                } else {
                    tanggalAkhir.setCustomValidity('');
                }
            }

            if (tanggalMulai && tanggalAkhir) {
                tanggalMulai.addEventListener('change', sinkronkanBatasTanggal);
                tanggalAkhir.addEventListener('change', sinkronkanBatasTanggal);
                sinkronkanBatasTanggal();
            }

            if (filterForm) {
                filterForm.addEventListener('submit', function (event) {
                    sinkronkanBatasTanggal();

                    if (tanggalMulai && tanggalAkhir &&
                        tanggalMulai.value && tanggalAkhir.value &&
                        tanggalMulai.value > tanggalAkhir.value) {
                        event.preventDefault();
                        tanggalAkhir.reportValidity();
                    }
                });
            }

            const layananCanvas = document.getElementById('chartLayanan');
            const layananLabels = layananCanvas ? JSON.parse(layananCanvas.dataset.labels || '[]') : [];
            const layananValues = layananCanvas ? JSON.parse(layananCanvas.dataset.values || '[]') : [];

            const commonFont = { family: 'DM Sans', size: 11 };
            if (layananCanvas) {
                new Chart(layananCanvas, {
                    type: 'bar',
                    data: {
                        labels: layananLabels,
                        datasets: [{
                            label: 'Jumlah Pengajuan',
                            data: layananValues,
                            // Warna ditentukan berdasarkan nama layanan, bukan urutan data.
                            // Dengan demikian warna Ketenagalistrikan tetap hijau walaupun urutan berubah.
                            backgroundColor: layananLabels.map(label => {
                                const nama = String(label).toLowerCase();

                                if (nama.includes('energi baru')) return 'rgba(198,107,50,.78)';
                                if (nama.includes('geologi')) return 'rgba(72,119,190,.72)';
                                if (nama.includes('ketenagalistrikan')) return 'rgba(52,142,101,.78)';
                                if (nama.includes('laboratorium')) return 'rgba(164,122,32,.72)';
                                if (nama.includes('mineral')) return 'rgba(129,105,170,.72)';

                                return 'rgba(150,150,150,.72)';
                            }),
                            borderColor: layananLabels.map(label => {
                                const nama = String(label).toLowerCase();

                                if (nama.includes('energi baru')) return '#C66B32';
                                if (nama.includes('geologi')) return '#4877BE';
                                if (nama.includes('ketenagalistrikan')) return '#348E65';
                                if (nama.includes('laboratorium')) return '#A47A20';
                                if (nama.includes('mineral')) return '#8169AA';

                                return '#969696';
                            }),
                            borderWidth: 1,
                            borderRadius: 8,
                            maxBarThickness: 42
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { display: false }, tooltip: { backgroundColor: '#292F36', padding: 11, titleFont: commonFont, bodyFont: commonFont } },
                        scales: {
                            x: { grid: { display: false }, ticks: { color: '#7B828A', font: commonFont } },
                            y: { beginAtZero: true, ticks: { precision: 0, stepSize: 1, color: '#7B828A', font: commonFont }, grid: { color: 'rgba(41,47,54,.07)' } }
                        }
                    }
                });
            }

            const statusCanvas = document.getElementById('chartStatus');
            const statusLabels = statusCanvas ? JSON.parse(statusCanvas.dataset.labels || '[]') : [];
            const statusValues = statusCanvas ? JSON.parse(statusCanvas.dataset.values || '[]') : [];
            if (statusCanvas) {
                new Chart(statusCanvas, {
                    type: 'doughnut',
                    data: {
                        labels: statusLabels,
                        datasets: [{
                            data: statusValues,
                            backgroundColor: ['#C66B32','#4877BE','#348E65','#A47A20','#8169AA','#B85C5C','#4D9A9A'],
                            borderColor: '#FFFFFF',
                            borderWidth: 3,
                            hoverOffset: 7
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        cutout: '67%',
                        plugins: {
                            legend: { position: 'bottom', labels: { usePointStyle: true, pointStyle: 'circle', padding: 16, color: '#68717A', font: commonFont } },
                            tooltip: { backgroundColor: '#292F36', padding: 11, titleFont: commonFont, bodyFont: commonFont }
                        }
                    }
                });
            }

            const trenCanvas = document.getElementById('chartTren');
            const trenLabels = trenCanvas ? JSON.parse(trenCanvas.dataset.labels || '[]') : [];
            const trenValues = trenCanvas ? JSON.parse(trenCanvas.dataset.values || '[]') : [];

            if (trenCanvas) {
                new Chart(trenCanvas, {
                    type: 'line',
                    data: {
                        labels: trenLabels,
                        datasets: [{
                            label: 'Jumlah Pengajuan',
                            data: trenValues,
                            borderColor: '#C66B32',
                            backgroundColor: 'rgba(198,107,50,.12)',
                            borderWidth: 3,
                            fill: true,
                            tension: 0.35,
                            pointRadius: 5,
                            pointHoverRadius: 7,
                            pointBackgroundColor: '#C66B32',
                            pointBorderColor: '#FFFFFF',
                            pointBorderWidth: 2
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: { display: false },
                            tooltip: { backgroundColor: '#292F36', padding: 11, titleFont: commonFont, bodyFont: commonFont }
                        },
                        scales: {
                            x: { grid: { display: false }, ticks: { color: '#7B828A', font: commonFont } },
                            y: { beginAtZero: true, ticks: { precision: 0, stepSize: 1, color: '#7B828A', font: commonFont }, grid: { color: 'rgba(41,47,54,.07)' } }
                        }
                    }
                });
            }

            // Grafik pie proporsi pengajuan per layanan
            const proporsiCanvas = document.getElementById('chartProporsi');
            const proporsiLabels = proporsiCanvas ? JSON.parse(proporsiCanvas.dataset.labels || '[]') : [];
            const proporsiValues = proporsiCanvas ? JSON.parse(proporsiCanvas.dataset.values || '[]') : [];

            if (proporsiCanvas) {
                new Chart(proporsiCanvas, {
                    type: 'pie',
                    data: {
                        labels: proporsiLabels,
                        datasets: [{
                            data: proporsiValues,
                            backgroundColor: ['#C66B32','#4877BE','#348E65','#A47A20','#8169AA'],
                            borderColor: '#FFFFFF',
                            borderWidth: 3,
                            hoverOffset: 7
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
                                    pointStyle: 'circle',
                                    padding: 14,
                                    color: '#68717A',
                                    font: commonFont
                                }
                            },
                            tooltip: {
                                backgroundColor: '#292F36',
                                padding: 11,
                                titleFont: commonFont,
                                bodyFont: commonFont
                            }
                        }
                    }
                });
            }
        });
    </script>

</body>
</html>
