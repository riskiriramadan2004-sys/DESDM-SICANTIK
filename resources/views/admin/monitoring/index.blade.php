
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Monitoring Sistem | SICANTIK ESDM</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Playfair+Display:wght@500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --charcoal: #292F36;
            --charcoal-light: #343D46;
            --copper: #C66B32;
            --copper-dark: #A95425;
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

        body {
            margin: 0;
            min-height: 100vh;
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

        .topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            min-height: 88px;
            padding: 17px clamp(20px, 4vw, 55px);
            background: #fff;
            border-bottom: 1px solid var(--border);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 13px;
        }

        .brand-logo {
            display: grid;
            place-items: center;
            width: 44px;
            height: 44px;
            border-radius: 13px;
            background: var(--copper);
            color: #fff;
            font-size: 22px;
            font-weight: 700;
        }

        .brand strong {
            display: block;
            color: var(--charcoal);
            font-size: 18px;
            letter-spacing: 1.5px;
        }

        .brand small {
            color: var(--muted);
            font-size: 9px;
            letter-spacing: 2px;
        }

        .topbar-label {
            color: var(--muted);
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 1px;
        }

        .container {
            width: min(100% - 40px, 1450px);
            margin: 0 auto;
            padding: 35px 0 45px;
        }

        .breadcrumb {
            display: flex;
            flex-wrap: wrap;
            gap: 9px;
            margin-bottom: 23px;
            color: var(--muted);
            font-size: 11px;
        }

        .breadcrumb a {
            color: var(--copper-dark);
            font-weight: 700;
        }

        .breadcrumb a:hover {
            text-decoration: underline;
        }

        .page-header {
            position: relative;
            overflow: hidden;
            margin-bottom: 27px;
            padding: clamp(25px, 4vw, 38px);
            border-radius: 15px;
            background: var(--charcoal);
            color: #fff;
            box-shadow: var(--shadow);
        }

        .page-header::after {
            position: absolute;
            top: -85px;
            right: -35px;
            width: 230px;
            height: 230px;
            border: 1px solid rgba(198, 107, 50, .35);
            border-radius: 50%;
            content: "";
        }

        .header-content {
            position: relative;
            z-index: 1;
        }

        .eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            margin-bottom: 12px;
            color: #E9A578;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.8px;
            text-transform: uppercase;
        }

        .eyebrow::before {
            width: 23px;
            height: 2px;
            background: var(--copper);
            content: "";
        }

        .page-header h1 {
            margin: 0;
            font-family: 'Playfair Display', serif;
            font-size: clamp(27px, 3vw, 35px);
            font-weight: 600;
        }

        .page-header p {
            max-width: 650px;
            margin: 11px 0 0;
            color: #CDD1D5;
            font-size: 12px;
            line-height: 1.9;
        }

        .section-heading {
            margin-bottom: 17px;
        }

        .section-heading h2 {
            margin: 0;
            color: var(--charcoal);
            font-size: 17px;
            font-weight: 700;
        }

        .section-heading p {
            margin: 4px 0 0;
            color: var(--muted);
            font-size: 11px;
        }

        .monitoring-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 17px;
        }

        .monitoring-card {
            display: flex;
            flex-direction: column;
            min-width: 0;
            padding: 24px;
            border: 1px solid var(--border);
            border-radius: 13px;
            background: #fff;
            box-shadow: var(--shadow);
            transition: transform .22s ease, box-shadow .22s ease;
        }

        .monitoring-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 28px rgba(41, 47, 54, .09);
        }

        .card-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
        }

        .monitoring-icon {
            display: grid;
            place-items: center;
            width: 51px;
            height: 51px;
            border-radius: 12px;
            background: #F8EAE1;
            color: var(--copper-dark);
        }

        .monitoring-icon svg {
            width: 25px;
            height: 25px;
            stroke: currentColor;
        }

        .connected {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 9px;
            border-radius: 20px;
            background: var(--green-bg);
            color: var(--green);
            font-size: 9px;
            font-weight: 700;
        }

        .connected::before {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: #43A77D;
            content: "";
        }

        .monitoring-card h3 {
            margin: 20px 0 7px;
            color: var(--charcoal);
            font-size: 15px;
            font-weight: 700;
        }

        .monitoring-card p {
            flex: 1;
            min-height: 58px;
            margin: 0;
            color: var(--muted);
            font-size: 11px;
            line-height: 1.9;
        }

        .card-bottom {
            margin-top: 21px;
            padding-top: 17px;
            border-top: 1px solid #F0EEEA;
        }

        .btn-monitoring {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 9px;
            width: 100%;
            min-height: 42px;
            padding: 10px 14px;
            border: 1px solid #E8C6B0;
            border-radius: 8px;
            background: #FFF9F5;
            color: var(--copper-dark);
            font-size: 11px;
            font-weight: 700;
            transition: .2s ease;
        }

        .btn-monitoring:hover {
            border-color: var(--copper);
            background: var(--copper);
            color: #fff;
        }

        .btn-monitoring span {
            font-size: 16px;
        }

        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-top: 27px;
            padding: 10px 14px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--charcoal);
            font-size: 11px;
            font-weight: 700;
            transition: .2s ease;
        }

        .back-link:hover {
            border-color: var(--copper);
            color: var(--copper-dark);
        }

        .footer {
            margin-top: 35px;
            padding-top: 18px;
            border-top: 1px solid var(--border);
            color: #92979C;
            font-size: 10px;
            text-align: center;
        }

        @media (max-width: 900px) {
            .monitoring-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {
            .topbar {
                min-height: 75px;
                padding: 13px 17px;
            }

            .brand-logo {
                width: 39px;
                height: 39px;
            }

            .brand strong {
                font-size: 16px;
            }

            .topbar-label {
                display: none;
            }

            .container {
                width: min(100% - 30px, 1450px);
                padding-top: 23px;
            }

            .monitoring-grid {
                grid-template-columns: 1fr;
                gap: 13px;
            }

            .monitoring-card {
                padding: 20px;
            }

            .monitoring-card p {
                min-height: auto;
            }
        }

        @media (prefers-reduced-motion: reduce) {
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

<header class="topbar">
    <a href="{{ route('admin.dashboard') }}" class="brand">
        <div class="brand-logo">S</div>
        <div>
            <strong>SICANTIK</strong>
            <small>ESDM SULTENG</small>
        </div>
    </a>

    <div class="topbar-label">PUSAT MONITORING SISTEM</div>
</header>

<main class="container">

    <nav class="breadcrumb" aria-label="Breadcrumb">
        <a href="{{ route('admin.dashboard') }}">Dashboard</a>
        <span>/</span>
        <span>Monitoring Sistem</span>
    </nav>

    <section class="page-header">
        <div class="header-content">
            <div class="eyebrow">Sistem Administrasi ESDM</div>
            <h1>Monitoring Sistem</h1>
            <p>
                Pusat pemantauan pengajuan bantuan kelistrikan, layanan online,
                dan pengaduan masyarakat pada Sistem Informasi Pelayanan ESDM.
            </p>
        </div>
    </section>

    <section>
        <div class="section-heading">
            <h2>Modul Monitoring</h2>
            <p>Pilih modul yang ingin dipantau dan dikelola.</p>
        </div>

        <div class="monitoring-grid">

            <article class="monitoring-card">
                <div class="card-top">
                    <div class="monitoring-icon">
                        <svg viewBox="0 0 24 24" fill="none"
                             stroke-width="1.8" stroke-linecap="round"
                             stroke-linejoin="round">
                            <path d="m3 10 9-7 9 7"/>
                            <path d="M5 9v11h14V9"/>
                            <path d="M9 20v-7h6v7"/>
                        </svg>
                    </div>
                    <span class="connected">MODUL TERSEDIA</span>
                </div>

                <h3>Pengajuan Bantuan</h3>
                <p>
                    Monitoring pengajuan bantuan listrik masyarakat,
                    termasuk perkembangan dan status pengajuan.
                </p>

                <div class="card-bottom">
                    <a href="{{ route('admin.monitoring.bantuan') }}"
                       class="btn-monitoring">
                        Lihat Pengajuan <span>→</span>
                    </a>
                </div>
            </article>

            <article class="monitoring-card">
                <div class="card-top">
                    <div class="monitoring-icon">
                        <svg viewBox="0 0 24 24" fill="none"
                             stroke-width="1.8" stroke-linecap="round"
                             stroke-linejoin="round">
                            <path d="M7 3h10l4 4v14H3V3z"/>
                            <path d="M7 3v5h10V3"/>
                            <path d="M7 13h10M7 17h7"/>
                        </svg>
                    </div>
                    <span class="connected">MODUL TERSEDIA</span>
                </div>

                <h3>Layanan Online</h3>
                <p>
                    Monitoring pengajuan layanan online masyarakat
                    dan proses penanganan permohonan.
                </p>

                <div class="card-bottom">
                    <a href="{{ route('admin.monitoring.layanan') }}"
                       class="btn-monitoring">
                        Lihat Pengajuan <span>→</span>
                    </a>
                </div>
            </article>

            <article class="monitoring-card">
                <div class="card-top">
                    <div class="monitoring-icon">
                        <svg viewBox="0 0 24 24" fill="none"
                             stroke-width="1.8" stroke-linecap="round"
                             stroke-linejoin="round">
                            <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/>
                            <path d="M10 21h4"/>
                        </svg>
                    </div>
                    <span class="connected">MODUL TERSEDIA</span>
                </div>

                <h3>Pengaduan Masyarakat</h3>
                <p>
                    Monitoring pengaduan yang disampaikan masyarakat
                    beserta kategori, status, dan perkembangannya.
                </p>

                <div class="card-bottom">
                    <a href="{{ route('admin.monitoring.pengaduan') }}"
                       class="btn-monitoring">
                        Lihat Pengaduan <span>→</span>
                    </a>
                </div>
            </article>

        </div>
    </section>

    <a href="{{ route('admin.dashboard') }}" class="back-link">
        <span>←</span> Kembali ke Dashboard
    </a>

    <footer class="footer">
        SICANTIK ESDM &copy; {{ date('Y') }} — Sistem Informasi Pelayanan ESDM
    </footer>

</main>

</body>
</html>
