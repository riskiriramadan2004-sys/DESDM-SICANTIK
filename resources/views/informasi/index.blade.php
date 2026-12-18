
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monitoring BI | DESDM SICANTIK</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        :root {
            --charcoal: #292F36;
            --copper: #C66B32;
            --warm-white: #F5F5F3;
            --gray: #68717A;
        }

        body {
            margin: 0;
            background: var(--warm-white);
            color: var(--charcoal);
            font-family: 'Inter', Arial, sans-serif;
        }

        .topbar {
            padding: 20px 5%;
            background: var(--charcoal);
            border-bottom: 3px solid var(--copper);
            color: white;
        }

        .main-container {
            max-width: 1200px;
            margin: auto;
            padding: 35px 20px;
        }

        .page-card, .monitoring-card {
            padding: 25px;
            border: 1px solid #E3E5E6;
            border-radius: 14px;
            background: white;
            box-shadow: 0 8px 26px rgba(41,47,54,.05);
        }

        .monitoring-card {
            height: 100%;
            transition: .2s ease;
        }

        .monitoring-card:hover {
            transform: translateY(-4px);
            border-color: var(--copper);
        }

        .icon-box {
            width: 52px;
            height: 52px;
            display: grid;
            place-items: center;
            margin-bottom: 18px;
            border-radius: 12px;
            background: #FCEBDD;
            color: var(--copper);
            font-size: 22px;
        }

        .btn-monitoring {
            display: inline-block;
            padding: 10px 16px;
            border-radius: 8px;
            background: var(--copper);
            color: white;
            text-decoration: none;
            font-size: 12px;
            font-weight: 700;
        }

        .btn-monitoring:hover {
            background: #A95325;
            color: white;
        }

        .muted {
            color: var(--gray);
            font-size: 13px;
            line-height: 1.7;
        }
    </style>
</head>

<body>

<header class="topbar">
    <h5 class="mb-1 fw-bold">DESDM SICANTIK</h5>
    <small>Dinas Energi dan Sumber Daya Mineral Provinsi Sulawesi Tengah</small>
</header>

<main class="main-container">

    <section class="page-card mb-4">
        <h3 class="fw-bold mb-2">
            <i class="fa-solid fa-chart-line me-2" style="color:#C66B32"></i>
            Monitoring & Business Intelligence
        </h3>

        <p class="muted mb-0">
            Pusat pemantauan dan analisis data pengajuan
            Bantuan Listrik berdasarkan data operasional sistem.
        </p>
    </section>

    <h5 class="fw-bold mb-3">Modul Monitoring</h5>

    <div class="row g-4">

        <div class="col-lg-6 col-md-8">
            <div class="monitoring-card">

                <div class="icon-box">
                    <i class="fa-solid fa-bolt"></i>
                </div>

                <h5 class="fw-bold">Business Intelligence Bantuan Listrik</h5>

                <p class="muted">
                    Menampilkan ringkasan pengajuan, statistik status,
                    distribusi wilayah, dan tren pengajuan Bantuan Listrik.
                </p>

                <a href="{{ route('admin.monitoring.bantuan') }}"
                   class="btn-monitoring">
                    <i class="fa-solid fa-chart-column me-1"></i>
                    Buka Dashboard BI
                </a>

            </div>
        </div>

    </div>

</main>

</body>
</html>
