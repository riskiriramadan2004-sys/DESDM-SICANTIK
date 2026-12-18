
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>BI Kepegawaian | SICANTIK ESDM</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Playfair+Display:wght@500;600;700&display=swap" rel="stylesheet">

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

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
            --shadow: 0 8px 28px rgba(41,47,54,.045);
        }

        * { box-sizing: border-box; }

        body {
            margin: 0;
            background: var(--off-white);
            color: var(--text);
            font-family: 'DM Sans', sans-serif;
            font-size: 14px;
        }

        a { color: inherit; text-decoration: none; }

        .sidebar {
            position: fixed;
            inset: 0 auto 0 0;
            z-index: 10;
            width: 258px;
            height: 100vh;
            overflow-y: auto;
            padding: 28px 19px;
            background: var(--charcoal);
            color: white;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 13px;
            padding: 0 7px 29px;
            border-bottom: 1px solid rgba(255,255,255,.1);
        }

        .brand-logo {
            display: grid;
            place-items: center;
            width: 44px;
            height: 44px;
            border-radius: 13px;
            background: var(--copper);
            font-size: 23px;
            font-weight: 700;
        }

        .brand strong { display: block; font-size: 19px; letter-spacing: 1.7px; }
        .brand small { color: #C5C8CB; font-size: 10px; letter-spacing: 2px; }

        .menu-title {
            margin: 27px 10px 10px;
            color: #929AA2;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-transform: uppercase;
        }

        .menu-item {
            display: flex;
            align-items: center;
            gap: 12px;
            min-height: 45px;
            margin: 3px 0;
            padding: 10px 12px;
            border: 1px solid transparent;
            border-radius: 9px;
            color: #D2D5D8;
            font-size: 12px;
        }

        .menu-item:hover,
        .menu-item.active {
            border-color: rgba(198,107,50,.25);
            background: rgba(198,107,50,.16);
            color: #F0A879;
        }

        .menu-icon { width: 24px; text-align: center; font-size: 16px; }

        .sidebar-bottom { margin-top: 40px; }

        .account {
            padding: 14px;
            border: 1px solid rgba(255,255,255,.1);
            border-radius: 10px;
            background: rgba(255,255,255,.035);
        }

        .account small {
            display: block;
            margin-bottom: 5px;
            color: #9DA5AD;
            font-size: 9px;
        }

        .account strong { font-size: 12px; }

        .logout-btn {
            width: 100%;
            margin-top: 13px;
            padding: 12px;
            border: 1px solid rgba(255,255,255,.15);
            border-radius: 9px;
            background: transparent;
            color: white;
            cursor: pointer;
        }

        .main { min-height: 100vh; margin-left: 258px; }

        .topbar {
            position: sticky;
            top: 0;
            z-index: 5;
            display: flex;
            align-items: center;
            justify-content: space-between;
            min-height: 94px;
            padding: 18px 35px;
            border-bottom: 1px solid var(--border);
            background: rgba(255,255,255,.95);
        }

        .topbar h1 {
            margin: 0;
            color: var(--charcoal);
            font-family: 'Playfair Display', serif;
            font-size: 27px;
        }

        .topbar p { margin: 5px 0 0; color: var(--muted); font-size: 12px; }

        .profile { text-align: right; }
        .profile strong { display: block; color: var(--charcoal); font-size: 12px; }
        .profile span { color: var(--muted); font-size: 10px; }

        .content {
            max-width: 1600px;
            margin: auto;
            padding: 30px 35px 42px;
        }

        .welcome {
            margin-bottom: 25px;
            padding: 30px;
            border-radius: 15px;
            background: var(--charcoal);
            color: white;
            box-shadow: var(--shadow);
        }

        .eyebrow {
            color: #E9A578;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.8px;
            text-transform: uppercase;
        }

        .welcome h2 {
            margin: 12px 0 8px;
            font-family: 'Playfair Display', serif;
            font-size: 30px;
            font-weight: 500;
        }

        .welcome p {
            max-width: 700px;
            margin: 0;
            color: #CDD1D5;
            font-size: 12px;
            line-height: 1.9;
        }

        .snapshot {
            display: inline-block;
            margin-top: 17px;
            padding: 7px 12px;
            border: 1px solid rgba(255,255,255,.15);
            border-radius: 20px;
            color: #E9A578;
            font-size: 10px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0,1fr));
            gap: 15px;
        }

        .stat, .panel {
            border: 1px solid var(--border);
            border-radius: 12px;
            background: white;
            box-shadow: var(--shadow);
        }

        .stat { padding: 20px; }

        .stat-title { color: var(--muted); font-size: 11px; font-weight: 600; }

        .stat-number {
            margin-top: 13px;
            color: var(--charcoal);
            font-size: 30px;
            font-weight: 700;
        }

        .stat-caption { margin-top: 5px; color: #989DA2; font-size: 10px; }

        .section { margin-top: 30px; }

        .section-head { margin-bottom: 15px; }

        .section-head h2 {
            margin: 0;
            color: var(--charcoal);
            font-size: 17px;
        }

        .section-head p { margin: 4px 0 0; color: var(--muted); font-size: 11px; }

        .chart-grid {
            display: grid;
            grid-template-columns: repeat(2,minmax(0,1fr));
            gap: 16px;
        }

        .panel { min-width: 0; padding: 21px; }

        .panel h3 {
            margin: 0 0 18px;
            color: var(--charcoal);
            font-size: 13px;
        }

        .chart-box { position: relative; height: 270px; }

        .chart-box.tall { height: 330px; }

        .footer {
            margin-top: 35px;
            padding-top: 18px;
            border-top: 1px solid var(--border);
            color: #92979C;
            font-size: 10px;
            text-align: center;
        }

        @media(max-width:1100px) {
            .stats { grid-template-columns: repeat(2,minmax(0,1fr)); }
        }

        @media(max-width:850px) {
            .sidebar { position: relative; width: 100%; height: auto; }
            .main { margin-left: 0; }
            .chart-grid { grid-template-columns: 1fr; }
            .topbar { padding: 18px 20px; }
            .content { padding: 22px 20px; }
        }

        @media(max-width:500px) {
            .stats { grid-template-columns: 1fr; }
            .welcome { padding: 23px; }
            .welcome h2 { font-size: 25px; }
            .topbar h1 { font-size: 21px; }
        }
    </style>
</head>

<body>

<aside class="sidebar">
    <a href="{{ route('admin.dashboard') }}" class="brand">
        <div class="brand-logo">S</div>
        <div>
            <strong>SICANTIK</strong>
            <small>ESDM SULTENG</small>
        </div>
    </a>

    <div class="menu-title">Menu Utama</div>

    <a href="{{ route('admin.dashboard') }}" class="menu-item">
        <span class="menu-icon">⌂</span> Dashboard
    </a>

    <div class="menu-title">Monitoring Sistem</div>

    <a href="{{ route('admin.informasi.index') }}" class="menu-item">
        <span class="menu-icon">♙</span> Data Kepegawaian
    </a>

    <a href="{{ route('admin.bi-kepegawaian.index') }}" class="menu-item active">
        <span class="menu-icon">▥</span> BI Kepegawaian
    </a>

    <a href="{{ route('admin.monitoring.pengaduan') }}" class="menu-item">
        <span class="menu-icon">▤</span> Monitoring Pengaduan
    </a>

    <a href="{{ route('admin.monitoring.bantuan') }}" class="menu-item">
        <span class="menu-icon">ϟ</span> Monitoring Bantuan
    </a>

    <a href="{{ route('admin.monitoring.layanan') }}" class="menu-item">
        <span class="menu-icon">▣</span> Monitoring Layanan
    </a>

    <div class="menu-title">Manajemen</div>

    <a href="{{ route('admin.users.index') }}" class="menu-item">
        <span class="menu-icon">♧</span> Manajemen User
    </a>

    <div class="sidebar-bottom">
        <div class="account">
            <small>LOGIN SEBAGAI</small>
            <strong>{{ auth()->user()->name ?? 'Administrator' }}</strong>
        </div>

        <form action="{{ route('admin.logout') }}" method="POST"
              onsubmit="return confirm('Apakah Anda yakin ingin keluar dari sistem?')">
            @csrf
            <button type="submit" class="logout-btn">↪ Keluar dari Sistem</button>
        </form>
    </div>
</aside>

<main class="main">

    <header class="topbar">
        <div>
            <h1>Business Intelligence Kepegawaian</h1>
            <p>Sistem Informasi Pelayanan ESDM — SICANTIK</p>
        </div>

        <div class="profile">
            <strong>{{ auth()->user()->name ?? 'Administrator' }}</strong>
            <span>Administrator Sistem</span>
        </div>
    </header>

    <div class="content">

        <section class="welcome">
            <div class="eyebrow">Analisis Data Kepegawaian</div>
            <h2>Dashboard BI Kepegawaian</h2>
            <p>
                Ringkasan dan analisis komposisi sumber daya manusia berdasarkan
                jenis kelamin, pendidikan, status kepegawaian, unit kerja,
                serta kelompok umur.
            </p>

            <span class="snapshot">
                Snapshot data:
                {{ $snapshot ? \Carbon\Carbon::parse($snapshot)->format('d F Y') : 'Belum tersedia' }}
            </span>
        </section>

        <section class="stats">
            <div class="stat">
                <div class="stat-title">Total Pegawai</div>
                <div class="stat-number">{{ number_format($totalPegawai, 0, ',', '.') }}</div>
                <div class="stat-caption">Berdasarkan snapshot terbaru</div>
            </div>

            <div class="stat">
                <div class="stat-title">Rata-rata Umur</div>
                <div class="stat-number">
                    {{ $rataRataUmur !== null ? number_format($rataRataUmur, 1, ',', '.') : '-' }}
                </div>
                <div class="stat-caption">Tahun</div>
            </div>

            <div class="stat">
                <div class="stat-title">Rata-rata Masa Kerja</div>
                <div class="stat-number">
                    {{ $rataRataMasaKerja !== null ? number_format($rataRataMasaKerja, 1, ',', '.') : '-' }}
                </div>
                <div class="stat-caption">Tahun</div>
            </div>
        </section>

        <section class="section">
            <div class="section-head">
                <h2>Komposisi Pegawai</h2>
                <p>Distribusi pegawai berdasarkan karakteristik demografis dan pendidikan.</p>
            </div>

            <div class="chart-grid">
                <div class="panel">
                    <h3>Komposisi Jenis Kelamin</h3>
                    <div class="chart-box">
                        <canvas id="genderChart"></canvas>
                    </div>
                </div>

                <div class="panel">
                    <h3>Distribusi Pendidikan Terakhir</h3>
                    <div class="chart-box">
                        <canvas id="educationChart"></canvas>
                    </div>
                </div>

                <div class="panel">
                    <h3>Status Pegawai</h3>
                    <div class="chart-box">
                        <canvas id="statusChart"></canvas>
                    </div>
                </div>

                <div class="panel">
                    <h3>Status Kepegawaian</h3>
                    <div class="chart-box">
                        <canvas id="employmentChart"></canvas>
                    </div>
                </div>
            </div>
        </section>

        <section class="section">
            <div class="section-head">
                <h2>Analisis Struktur dan Usia Pegawai</h2>
                <p>Gambaran persebaran pegawai berdasarkan unit kerja dan kelompok umur.</p>
            </div>

            <div class="chart-grid">
                <div class="panel">
                    <h3>Jumlah Pegawai Berdasarkan Unit Kerja</h3>
                    <div class="chart-box tall">
                        <canvas id="unitChart"></canvas>
                    </div>
                </div>

                <div class="panel">
                    <h3>Distribusi Kelompok Umur</h3>
                    <div class="chart-box tall">
                        <canvas id="ageChart"></canvas>
                    </div>
                </div>
            </div>
        </section>

        <footer class="footer">
            SICANTIK ESDM &copy; {{ date('Y') }} — Business Intelligence Kepegawaian
        </footer>

    </div>
</main>

<script>
    const chartFont = {
        family: 'DM Sans',
        size: 11
    };

    const copper = '#C66B32';
    const charcoal = '#343D46';

    function createChart(id, type, labels, values, label, options = {}) {
        const canvas = document.getElementById(id);

        new Chart(canvas, {
            type: type,
            data: {
                labels: labels,
                datasets: [{
                    label: label,
                    data: values,
                    backgroundColor: options.colors || [
                        '#C66B32', '#343D46', '#D99A70',
                        '#8D969E', '#267B5E', '#E8C6B0'
                    ],
                    borderColor: '#FFFFFF',
                    borderWidth: 2,
                    borderRadius: type === 'bar' ? 5 : 0
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                indexAxis: options.horizontal ? 'y' : 'x',
                plugins: {
                    legend: {
                        display: options.legend ?? (type === 'doughnut' || type === 'pie'),
                        position: 'bottom',
                        labels: {
                            font: chartFont,
                            usePointStyle: true,
                            padding: 17
                        }
                    },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return ' ' + context.label + ': ' + context.parsed.y !== undefined
                                    ? context.parsed.y
                                    : context.parsed;
                            }
                        }
                    }
                },
                scales: ['bar', 'line'].includes(type) ? {
                    x: {
                        ticks: { font: chartFont },
                        grid: { display: false }
                    },
                    y: {
                        beginAtZero: true,
                        ticks: { precision: 0, font: chartFont },
                        grid: { color: '#F0EEEA' }
                    }
                } : {}
            }
        });
    }

    function chartData(collection) {
        return {
            labels: collection.map(item => item.label),
            values: collection.map(item => Number(item.total))
        };
    }

    const gender = chartData(@json($gender));
    const education = chartData(@json($pendidikan));
    const status = chartData(@json($status));
    const employment = chartData(@json($statusKepegawaian));
    const units = chartData(@json($unitKerja));
    const ages = chartData(@json($kelompokUmur));

    createChart('genderChart', 'doughnut', gender.labels, gender.values, 'Pegawai');
    createChart('educationChart', 'bar', education.labels, education.values, 'Pegawai');
    createChart('statusChart', 'doughnut', status.labels, status.values, 'Pegawai');
    createChart('employmentChart', 'bar', employment.labels, employment.values, 'Pegawai');
    createChart('unitChart', 'bar', units.labels, units.values, 'Pegawai', {
        horizontal: true,
        legend: false
    });
    createChart('ageChart', 'bar', ages.labels, ages.values, 'Pegawai', {
        legend: false
    });
</script>

</body>
</html>
