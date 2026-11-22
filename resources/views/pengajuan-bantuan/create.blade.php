
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pengajuan Bantuan Listrik - SICANTIK</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root {
            --charcoal: #292F36;
            --copper: #C66B32;
            --copper-dark: #A95425;
            --warm-white: #F5F5F3;
            --white: #FFFFFF;
            --gray: #68717A;
            --gray-light: #E7E7E3;
            --pale-copper: #FCEBDD;
            --danger: #C0392B;
            --success: #26734D;
            --shadow: 0 12px 35px rgba(41,47,54,.07);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        [hidden] { display: none !important; }

        html { background: var(--charcoal); }

        body {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            font-family: 'Inter', sans-serif;
            background: var(--warm-white);
            color: var(--charcoal);
            line-height: 1.6;
        }

        a { text-decoration: none; }

        button, input, textarea { font: inherit; }

        a:focus-visible, button:focus-visible,
        input:focus-visible, textarea:focus-visible {
            outline: 3px solid rgba(198,107,50,.35);
            outline-offset: 3px;
        }

        .header {
            position: relative;
            overflow: hidden;
            color: var(--white);
            padding: 18px clamp(20px,8vw,150px);
            border-bottom: 3px solid var(--copper);
            box-shadow: 0 4px 15px rgba(0,0,0,.08);
            background:
                linear-gradient(115deg,transparent 49.5%,rgba(230,160,120,.35) 50%,transparent 50.5%) 80% 0/150px 100% no-repeat,
                linear-gradient(270deg,rgba(198,107,50,.4),transparent 55%),
                var(--charcoal);
        }

        .header-inner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
        }

        .brand-link {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 0;
            color: inherit;
        }

        .brand-logo {
            width: 50px;
            height: 50px;
            flex-shrink: 0;
            object-fit: contain;
        }

        .brand h1 {
            font-family: 'Plus Jakarta Sans',sans-serif;
            font-size: 22px;
            font-weight: 800;
            letter-spacing: .5px;
        }

        .brand p {
            color: #D1D5D8;
            font-size: 12px;
            margin-top: 3px;
        }

        .brand-line {
            width: 35px;
            height: 3px;
            margin-top: 6px;
            border-radius: 5px;
            background: var(--copper);
        }

        .header-link {
            display: inline-flex;
            align-items: center;
            height: 38px;
            padding: 0 16px;
            border: 1px solid rgba(255,255,255,.65);
            border-radius: 10px;
            color: white;
            font-size: 13px;
            font-weight: 600;
            white-space: nowrap;
            transition: .2s;
        }

        .header-link:hover {
            background: white;
            color: var(--charcoal);
        }

        .container {
            width: 100%;
            max-width: 950px;
            margin: 0 auto;
            padding: 42px 20px 65px;
            flex: 1;
        }

        .back {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            color: var(--gray);
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 25px;
            transition: .2s;
        }

        .back:hover {
            color: var(--copper);
            transform: translateX(-3px);
        }

        .service-info {
            position: relative;
            overflow: hidden;
            background: var(--charcoal);
            color: white;
            border-radius: 16px;
            padding: 30px;
            margin-bottom: 25px;
            box-shadow: var(--shadow);
        }

        .service-info::after {
            content: "";
            position: absolute;
            width: 190px;
            height: 190px;
            border: 35px solid rgba(198,107,50,.12);
            border-radius: 50%;
            right: -55px;
            top: -75px;
        }

        .badge {
            display: inline-block;
            background: rgba(198,107,50,.17);
            color: #F2B58D;
            border: 1px solid rgba(198,107,50,.35);
            padding: 6px 13px;
            border-radius: 30px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .7px;
            text-transform: uppercase;
            margin-bottom: 14px;
        }

        .service-info h2 {
            position: relative;
            z-index: 1;
            font-family: 'Plus Jakarta Sans',sans-serif;
            font-size: 25px;
            font-weight: 800;
            margin-bottom: 8px;
        }

        .service-info p {
            position: relative;
            z-index: 1;
            color: #D1D5D8;
            font-size: 13px;
            line-height: 1.8;
        }

        .form-card {
            background: white;
            border: 1px solid var(--gray-light);
            border-radius: 16px;
            padding: 32px;
            box-shadow: var(--shadow);
        }

        .form-title {
            font-family: 'Plus Jakarta Sans',sans-serif;
            font-size: 22px;
            font-weight: 800;
        }

        .form-subtitle {
            color: var(--gray);
            font-size: 13px;
            margin: 7px 0 25px;
        }

        .required { color: var(--copper); font-weight: 700; }
        .optional { color: var(--gray); font-size: 11px; font-weight: 400; }

        .alert {
            padding: 15px 18px;
            margin-bottom: 22px;
            border: 1px solid #F0B7B1;
            border-radius: 10px;
            background: #FFF1F0;
            color: #922B21;
            font-size: 13px;
        }

        .alert ul { margin: 8px 0 0 20px; }
        .alert small { display: block; margin-top: 10px; }
        .alert-close {
            float: right;
            border: 0;
            background: transparent;
            color: inherit;
            font-size: 22px;
            cursor: pointer;
        }

        .progress-card {
            padding: 17px;
            margin-bottom: 28px;
            border: 1px solid var(--gray-light);
            border-radius: 12px;
            background: #FAFAF8;
        }

        .progress-head {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            margin-bottom: 10px;
            color: var(--gray);
            font-size: 12px;
            font-weight: 600;
        }

        .progress-head strong { color: var(--copper-dark); }

        .progress-bar {
            height: 8px;
            overflow: hidden;
            border-radius: 20px;
            background: #E9E9E5;
        }

        .progress-fill {
            display: block;
            width: 0;
            height: 100%;
            border-radius: inherit;
            background: linear-gradient(90deg,var(--copper),#E69A68);
            transition: width .25s ease;
        }

        .form-section {
            padding: 25px 0;
            border-bottom: 1px solid var(--gray-light);
        }

        .section-heading {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 22px;
        }

        .section-number {
            display: grid;
            place-items: center;
            width: 34px;
            height: 34px;
            flex-shrink: 0;
            border-radius: 10px;
            background: var(--pale-copper);
            color: var(--copper-dark);
            font-weight: 800;
            font-size: 14px;
        }

        .section-heading h3 {
            font-family: 'Plus Jakarta Sans',sans-serif;
            font-size: 16px;
            font-weight: 800;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2,minmax(0,1fr));
            gap: 20px;
        }

        .form-group { min-width: 0; }
        .form-group.full { grid-column: 1/-1; }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: var(--charcoal);
            font-size: 12px;
            font-weight: 700;
        }

        .form-group input:not([type="file"]),
        .form-group textarea {
            width: 100%;
            min-height: 46px;
            padding: 11px 13px;
            border: 1px solid #DCDDD9;
            border-radius: 9px;
            background: #FCFCFB;
            color: var(--charcoal);
            font-size: 13px;
            transition: border .2s,box-shadow .2s,background .2s;
        }

        .form-group textarea {
            min-height: 110px;
            resize: vertical;
        }

        .form-group input:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: var(--copper);
            background: white;
            box-shadow: 0 0 0 3px rgba(198,107,50,.1);
        }

        .form-group input::placeholder,
        .form-group textarea::placeholder { color: #A0A5A8; }

        .form-group .invalid {
            border-color: var(--danger) !important;
            background: #FFF8F7 !important;
        }

        .field-error {
            display: block;
            margin-top: 6px;
            color: var(--danger);
            font-size: 11px;
        }

        .help-text {
            display: block;
            margin-top: 7px;
            color: var(--gray);
            font-size: 11px;
        }

        .file-drop {
            position: relative;
            padding: 18px;
            border: 1px dashed #C9C9C3;
            border-radius: 11px;
            background: #FCFCFA;
            transition: .2s;
        }

        .file-drop:hover,
        .file-drop.dragging {
            border-color: var(--copper);
            background: #FFF9F4;
        }

        .file-input {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            opacity: 0;
            cursor: pointer;
        }

        .file-empty {
            display: flex;
            align-items: center;
            gap: 13px;
            pointer-events: none;
        }

        .file-icon {
            display: grid;
            place-items: center;
            width: 42px;
            height: 42px;
            border-radius: 10px;
            background: var(--pale-copper);
            color: var(--copper-dark);
            font-size: 23px;
            font-weight: 700;
        }

        .file-empty strong {
            display: block;
            font-size: 12px;
        }

        .file-empty strong em {
            color: var(--copper-dark);
            font-style: normal;
        }

        .file-empty small {
            display: block;
            margin-top: 4px;
            color: var(--gray);
            font-size: 11px;
        }

        .file-chosen {
            position: relative;
            z-index: 2;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .file-thumb {
            display: grid;
            place-items: center;
            width: 42px;
            height: 42px;
            flex-shrink: 0;
            border-radius: 9px;
            background: var(--pale-copper);
            color: var(--copper-dark);
            font-size: 11px;
            font-weight: 800;
        }

        .file-meta { min-width: 0; flex: 1; }
        .file-name {
            display: block;
            overflow: hidden;
            color: var(--charcoal);
            font-size: 12px;
            font-weight: 700;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .file-size {
            display: block;
            color: var(--gray);
            font-size: 11px;
        }

        .file-remove {
            position: relative;
            z-index: 3;
            padding: 7px 11px;
            border: 1px solid #E5C4BD;
            border-radius: 7px;
            background: white;
            color: var(--danger);
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
        }

        .file-remove:hover { background: #FFF1F0; }

        .form-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            padding-top: 28px;
        }

        .btn {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            min-height: 45px;
            padding: 0 20px;
            border: 0;
            border-radius: 9px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: .2s;
        }

        .btn-secondary {
            border: 1px solid #D8D9D5;
            background: white;
            color: var(--charcoal);
        }

        .btn-secondary:hover { background: #F3F3F0; }

        .btn-primary {
            background: var(--copper);
            color: white;
            box-shadow: 0 5px 13px rgba(198,107,50,.2);
        }

        .btn-primary:hover {
            background: var(--copper-dark);
            transform: translateY(-1px);
        }

        .btn-primary:disabled {
            opacity: .65;
            cursor: wait;
            transform: none;
        }

        .footer {
            padding: 25px 20px;
            background: var(--charcoal);
            color: white;
            text-align: center;
            font-size: 12px;
        }

        .footer .muted {
            margin-top: 5px;
            color: #AEB4B8;
            font-size: 11px;
        }

        @media(max-width:650px) {
            .container { padding: 25px 14px 40px; }
            .form-card { padding: 22px 17px; }
            .service-info { padding: 24px 20px; }
            .service-info h2 { font-size: 21px; }
            .form-grid { grid-template-columns: 1fr; gap: 16px; }
            .form-group.full { grid-column: auto; }
            .header { padding: 14px 16px; }
            .brand-logo { width: 42px; height: 42px; }
            .brand h1 { font-size: 18px; }
            .brand p { font-size: 10px; }
            .header-link { height: 34px; padding: 0 10px; font-size: 11px; }
            .form-actions { flex-direction: column-reverse; align-items: stretch; }
            .btn { width: 100%; }
        }

        @media(max-width:400px) {
            .brand p, .brand-line { display: none; }
            .header-inner { gap: 7px; }
            .header-link { font-size: 10px; }
        }

        @media(prefers-reduced-motion:reduce) {
            *,*::before,*::after {
                scroll-behavior: auto !important;
                transition: none !important;
                animation: none !important;
            }
        }
    </style>
</head>

<body>

<header class="header">
    <div class="header-inner">
        <a class="brand-link" href="{{ url('/') }}">
            <img src="{{ asset('images/logo-sulawesi-tengah.png') }}"
                 alt="Logo Sulawesi Tengah" class="brand-logo">
            <div class="brand">
                <h1>SICANTIK</h1>
                <p>Dinas Energi dan Sumber Daya Mineral</p>
                <div class="brand-line"></div>
            </div>
        </a>

        <a class="header-link" href="{{ route('information.index') }}">
            Informasi ESDM
        </a>
    </div>
</header>

<main class="container">

    <a href="{{ url('/') }}" class="back" data-confirm-leave>
        ← Kembali ke Beranda
    </a>

    <section class="service-info">
        <span class="badge">Bantuan Listrik</span>
        <h2>Pengajuan Bantuan Listrik</h2>
        <p>
            Silakan lengkapi data berikut untuk mengajukan bantuan listrik.
            Pastikan data dan dokumen yang Anda kirim benar dan sesuai dengan identitas Anda.
        </p>
    </section>

    <section class="form-card">
        <h2 class="form-title">Data Pengajuan Bantuan</h2>
        <p class="form-subtitle">
            Lengkapi seluruh informasi yang diperlukan. Kolom bertanda
            <span class="required">*</span> wajib diisi.
        </p>

        @if ($errors->any())
            <div class="alert" id="serverAlert" role="alert" tabindex="-1">
                <strong>Periksa kembali data yang Anda masukkan.</strong>
                <ul>
                    @foreach ($errors->all() as $error)
                        <li>{{ $error }}</li>
                    @endforeach
                </ul>
                <small>
                    Demi keamanan, browser tidak menyimpan file yang sudah dipilih.
                    Silakan pilih ulang dokumen sebelum mengirim kembali.
                </small>
            </div>
        @endif

        <div class="alert" id="clientAlert" role="alert" hidden>
            <button type="button" class="alert-close" id="alertClose" aria-label="Tutup">&times;</button>
            <strong>Periksa kembali data Anda.</strong>
            <ul id="clientAlertList"></ul>
        </div>

        <form id="pengajuanForm"
              action="{{ route('pengajuan-bantuan.store') }}"
              method="POST"
              enctype="multipart/form-data"
              novalidate>

            @csrf

            <div class="progress-card" aria-live="polite">
                <div class="progress-head">
                    <span>Kelengkapan formulir</span>
                    <strong id="progressText">0 dari 16 kolom</strong>
                </div>
                <div class="progress-bar" role="progressbar"
                     aria-valuemin="0" aria-valuemax="100"
                     aria-valuenow="0" id="progressBar">
                    <span class="progress-fill" id="progressFill"></span>
                </div>
            </div>

            <div class="form-section">
                <div class="section-heading">
                    <div class="section-number">1</div>
                    <h3>Data Pemohon</h3>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="nik">NIK <span class="required">*</span></label>
                        <input type="text" id="nik" name="nik"
                               value="{{ old('nik') }}" maxlength="16"
                               inputmode="numeric" autocomplete="off"
                               placeholder="Masukkan 16 digit NIK" required>
                    </div>

                    <div class="form-group">
                        <label for="nomor_kk">Nomor KK <span class="required">*</span></label>
                        <input type="text" id="nomor_kk" name="nomor_kk"
                               value="{{ old('nomor_kk') }}" maxlength="16"
                               inputmode="numeric" autocomplete="off"
                               placeholder="Masukkan 16 digit nomor KK" required>
                    </div>

                    <div class="form-group">
                        <label for="nama_lengkap">Nama Lengkap <span class="required">*</span></label>
                        <input type="text" id="nama_lengkap" name="nama_lengkap"
                               value="{{ old('nama_lengkap') }}" maxlength="255"
                               autocomplete="name" placeholder="Masukkan nama lengkap" required>
                    </div>

                    <div class="form-group">
                        <label for="nomor_hp">Nomor HP <span class="required">*</span></label>
                        <input type="text" id="nomor_hp" name="nomor_hp"
                               value="{{ old('nomor_hp') }}" maxlength="20"
                               inputmode="tel" autocomplete="tel"
                               placeholder="Contoh: 08xxxxxxxxxx" required>
                    </div>
                </div>
            </div>

            <div class="form-section">
                <div class="section-heading">
                    <div class="section-number">2</div>
                    <h3>Alamat Pemohon</h3>
                </div>

                <div class="form-grid">
                    <div class="form-group full">
                        <label for="alamat">Alamat Lengkap <span class="required">*</span></label>
                        <textarea id="alamat" name="alamat"
                                  autocomplete="street-address"
                                  placeholder="Masukkan alamat lengkap"
                                  required>{{ old('alamat') }}</textarea>
                    </div>

                    <div class="form-group">
                        <label for="desa_kelurahan">Desa/Kelurahan <span class="required">*</span></label>
                        <input type="text" id="desa_kelurahan" name="desa_kelurahan"
                               value="{{ old('desa_kelurahan') }}" maxlength="255"
                               placeholder="Desa/Kelurahan" required>
                    </div>

                    <div class="form-group">
                        <label for="kecamatan">Kecamatan <span class="required">*</span></label>
                        <input type="text" id="kecamatan" name="kecamatan"
                               value="{{ old('kecamatan') }}" maxlength="255"
                               placeholder="Kecamatan" required>
                    </div>

                    <div class="form-group">
                        <label for="kabupaten_kota">Kabupaten/Kota <span class="required">*</span></label>
                        <input type="text" id="kabupaten_kota" name="kabupaten_kota"
                               value="{{ old('kabupaten_kota') }}" maxlength="255"
                               autocomplete="address-level2"
                               placeholder="Kabupaten/Kota" required>
                    </div>

                    <div class="form-group">
                        <label for="provinsi">Provinsi <span class="required">*</span></label>
                        <input type="text" id="provinsi" name="provinsi"
                               value="{{ old('provinsi') }}" maxlength="255"
                               autocomplete="address-level1"
                               placeholder="Provinsi" required>
                    </div>
                </div>
            </div>

            <div class="form-section">
                <div class="section-heading">
                    <div class="section-number">3</div>
                    <h3>Kondisi Rumah dan Listrik</h3>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="status_kepemilikan_rumah">Status Kepemilikan Rumah <span class="required">*</span></label>
                        <input type="text" id="status_kepemilikan_rumah"
                               name="status_kepemilikan_rumah"
                               value="{{ old('status_kepemilikan_rumah') }}"
                               list="opsi-kepemilikan" maxlength="255"
                               placeholder="Pilih atau ketik" required>
                        <datalist id="opsi-kepemilikan">
                            <option value="Milik Sendiri"></option>
                            <option value="Sewa"></option>
                            <option value="Menumpang"></option>
                            <option value="Rumah Dinas"></option>
                        </datalist>
                    </div>

                    <div class="form-group">
                        <label for="kondisi_rumah">Kondisi Rumah <span class="required">*</span></label>
                        <input type="text" id="kondisi_rumah" name="kondisi_rumah"
                               value="{{ old('kondisi_rumah') }}"
                               list="opsi-kondisi" maxlength="255"
                               placeholder="Pilih atau ketik" required>
                        <datalist id="opsi-kondisi">
                            <option value="Permanen"></option>
                            <option value="Semi Permanen"></option>
                            <option value="Tidak Permanen"></option>
                        </datalist>
                    </div>

                    <div class="form-group">
                        <label for="sumber_listrik">Sumber Listrik Saat Ini <span class="required">*</span></label>
                        <input type="text" id="sumber_listrik" name="sumber_listrik"
                               value="{{ old('sumber_listrik') }}"
                               list="opsi-sumber" maxlength="255"
                               placeholder="Pilih atau ketik" required>
                        <datalist id="opsi-sumber">
                            <option value="Belum Ada Listrik"></option>
                            <option value="Menumpang Tetangga"></option>
                            <option value="PLN"></option>
                            <option value="Genset"></option>
                            <option value="Panel Surya"></option>
                        </datalist>
                    </div>

                    <div class="form-group">
                        <label for="daya_listrik">Daya Listrik <span class="required">*</span></label>
                        <input type="text" id="daya_listrik" name="daya_listrik"
                               value="{{ old('daya_listrik') }}"
                               list="opsi-daya" maxlength="255"
                               placeholder="Pilih atau ketik" required>
                        <datalist id="opsi-daya">
                            <option value="Belum Ada"></option>
                            <option value="450 VA"></option>
                            <option value="900 VA"></option>
                            <option value="1300 VA"></option>
                        </datalist>
                    </div>
                </div>
            </div>

            <div class="form-section">
                <div class="section-heading">
                    <div class="section-number">4</div>
                    <h3>Alasan Pengajuan</h3>
                </div>

                <div class="form-grid">
                    <div class="form-group full">
                        <label for="alasan_pengajuan">Alasan Pengajuan <span class="required">*</span></label>
                        <textarea id="alasan_pengajuan" name="alasan_pengajuan"
                                  rows="5"
                                  placeholder="Jelaskan alasan Anda mengajukan bantuan listrik"
                                  required>{{ old('alasan_pengajuan') }}</textarea>
                        <span class="help-text">
                            Jelaskan kondisi dan kebutuhan listrik Anda dengan jelas.
                        </span>
                    </div>
                </div>
            </div>

            <div class="form-section">
                <div class="section-heading">
                    <div class="section-number">5</div>
                    <h3>Dokumen Pendukung</h3>
                </div>

                <div class="form-grid">

                    <div class="form-group full">
                        <label for="dokumen_ktp">Dokumen KTP <span class="required">*</span></label>
                        <div class="file-drop">
                            <input type="file" class="file-input"
                                   id="dokumen_ktp" name="dokumen_ktp"
                                   accept=".pdf,.jpg,.jpeg,.png"
                                   data-required-file="true" required>
                            <div class="file-empty">
                                <span class="file-icon">↑</span>
                                <div>
                                    <strong><em>Pilih file</em> atau seret ke sini</strong>
                                    <small>PDF, JPG, JPEG, PNG · Maksimal 2 MB</small>
                                </div>
                            </div>
                            <div class="file-chosen" hidden>
                                <span class="file-thumb">FILE</span>
                                <div class="file-meta">
                                    <span class="file-name"></span>
                                    <small class="file-size"></small>
                                </div>
                                <button type="button" class="file-remove">Hapus</button>
                            </div>
                        </div>
                    </div>

                    <div class="form-group full">
                        <label for="dokumen_kk">Dokumen Kartu Keluarga <span class="required">*</span></label>
                        <div class="file-drop">
                            <input type="file" class="file-input"
                                   id="dokumen_kk" name="dokumen_kk"
                                   accept=".pdf,.jpg,.jpeg,.png"
                                   data-required-file="true" required>
                            <div class="file-empty">
                                <span class="file-icon">↑</span>
                                <div>
                                    <strong><em>Pilih file</em> atau seret ke sini</strong>
                                    <small>PDF, JPG, JPEG, PNG · Maksimal 2 MB</small>
                                </div>
                            </div>
                            <div class="file-chosen" hidden>
                                <span class="file-thumb">FILE</span>
                                <div class="file-meta">
                                    <span class="file-name"></span>
                                    <small class="file-size"></small>
                                </div>
                                <button type="button" class="file-remove">Hapus</button>
                            </div>
                        </div>
                    </div>

                    <div class="form-group full">
                        <label for="dokumen_pendukung">
                            Dokumen Pendukung Lainnya
                            <span class="optional">(opsional)</span>
                        </label>
                        <div class="file-drop">
                            <input type="file" class="file-input"
                                   id="dokumen_pendukung" name="dokumen_pendukung"
                                   accept=".pdf,.jpg,.jpeg,.png">
                            <div class="file-empty">
                                <span class="file-icon">↑</span>
                                <div>
                                    <strong><em>Pilih file</em> atau seret ke sini</strong>
                                    <small>PDF, JPG, JPEG, PNG · Maksimal 2 MB</small>
                                </div>
                            </div>
                            <div class="file-chosen" hidden>
                                <span class="file-thumb">FILE</span>
                                <div class="file-meta">
                                    <span class="file-name"></span>
                                    <small class="file-size"></small>
                                </div>
                                <button type="button" class="file-remove">Hapus</button>
                            </div>
                        </div>
                    </div>

                </div>
            </div>

            <div class="form-actions">
                <a href="{{ url('/') }}" class="btn btn-secondary" data-confirm-leave>
                    ← Kembali
                </a>

                <button type="submit" class="btn btn-primary" id="submitBtn">
                    <span data-label>Kirim Pengajuan</span>
                    <span aria-hidden="true">→</span>
                </button>
            </div>

        </form>
    </section>
</main>

<footer class="footer">
    <p><strong>Si Cantik</strong> - Dinas Energi dan Sumber Daya Mineral</p>
    <p class="muted">Layanan informasi dan pengajuan secara online</p>
</footer>

<script>
(function () {
    'use strict';

    const form = document.getElementById('pengajuanForm');
    const submitBtn = document.getElementById('submitBtn');
    const progressText = document.getElementById('progressText');
    const progressFill = document.getElementById('progressFill');
    const progressBar = document.getElementById('progressBar');
    const clientAlert = document.getElementById('clientAlert');
    const clientAlertList = document.getElementById('clientAlertList');

    const requiredFields = [
        'nik',
        'nomor_kk',
        'nama_lengkap',
        'nomor_hp',
        'alamat',
        'desa_kelurahan',
        'kecamatan',
        'kabupaten_kota',
        'provinsi',
        'status_kepemilikan_rumah',
        'kondisi_rumah',
        'sumber_listrik',
        'daya_listrik',
        'alasan_pengajuan',
        'dokumen_ktp',
        'dokumen_kk'
    ];

    function updateProgress() {
        let completed = 0;

        requiredFields.forEach(function (name) {
            const field = form.elements[name];

            if (!field) return;

            if (field.type === 'file') {
                if (field.files && field.files.length > 0) completed++;
            } else if (field.value.trim() !== '') {
                completed++;
            }
        });

        const percent = Math.round((completed / requiredFields.length) * 100);

        progressText.textContent = completed + ' dari ' + requiredFields.length + ' kolom';
        progressFill.style.width = percent + '%';
        progressBar.setAttribute('aria-valuenow', percent);
    }

    function showErrors(errors) {
        clientAlertList.innerHTML = '';

        errors.forEach(function (message) {
            const li = document.createElement('li');
            li.textContent = message;
            clientAlertList.appendChild(li);
        });

        clientAlert.hidden = false;
        clientAlert.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }

    function clearErrors() {
        clientAlert.hidden = true;
        clientAlertList.innerHTML = '';
        form.querySelectorAll('.invalid').forEach(function (field) {
            field.classList.remove('invalid');
        });
    }

    document.getElementById('alertClose').addEventListener('click', function () {
        clientAlert.hidden = true;
    });

    requiredFields.forEach(function (name) {
        const field = form.elements[name];
        if (!field) return;

        field.addEventListener('input', updateProgress);
        field.addEventListener('change', updateProgress);
    });

    document.querySelectorAll('.file-drop').forEach(function (drop) {
        const input = drop.querySelector('.file-input');
        const empty = drop.querySelector('.file-empty');
        const chosen = drop.querySelector('.file-chosen');
        const name = drop.querySelector('.file-name');
        const size = drop.querySelector('.file-size');
        const thumb = drop.querySelector('.file-thumb');
        const remove = drop.querySelector('.file-remove');

        function formatSize(bytes) {
            return bytes < 1024 * 1024
                ? (bytes / 1024).toFixed(1) + ' KB'
                : (bytes / (1024 * 1024)).toFixed(2) + ' MB';
        }

        function resetFile() {
            input.value = '';
            empty.hidden = false;
            chosen.hidden = true;
            updateProgress();
        }

        function displayFile(file) {
            if (!file) {
                resetFile();
                return;
            }

            const extension = file.name.split('.').pop().toUpperCase();
            name.textContent = file.name;
            size.textContent = formatSize(file.size);
            thumb.textContent = extension;
            empty.hidden = true;
            chosen.hidden = false;
            updateProgress();
        }

        input.addEventListener('change', function () {
            const file = input.files[0];
            if (!file) return;

            const allowed = ['pdf', 'jpg', 'jpeg', 'png'];
            const extension = file.name.split('.').pop().toLowerCase();

            if (!allowed.includes(extension)) {
                alert('Format file harus PDF, JPG, JPEG, atau PNG.');
                resetFile();
                return;
            }

            if (file.size > 2 * 1024 * 1024) {
                alert('Ukuran file maksimal 2 MB.');
                resetFile();
                return;
            }

            displayFile(file);
        });

        remove.addEventListener('click', function (event) {
            event.preventDefault();
            event.stopPropagation();
            resetFile();
        });

        drop.addEventListener('dragover', function (event) {
            event.preventDefault();
            drop.classList.add('dragging');
        });

        drop.addEventListener('dragleave', function () {
            drop.classList.remove('dragging');
        });

        drop.addEventListener('drop', function (event) {
            event.preventDefault();
            drop.classList.remove('dragging');

            const files = event.dataTransfer.files;
            if (!files.length) return;

            const transfer = new DataTransfer();
            transfer.items.add(files[0]);
            input.files = transfer.files;
            input.dispatchEvent(new Event('change', { bubbles: true }));
        });
    });

    form.addEventListener('submit', function (event) {
        clearErrors();

        const errors = [];
        const nik = form.elements.nik;
        const kk = form.elements.nomor_kk;
        const hp = form.elements.nomor_hp;

        if (!/^\d{16}$/.test(nik.value.trim())) {
            errors.push('NIK harus terdiri dari tepat 16 angka.');
            nik.classList.add('invalid');
        }

        if (!/^\d{16}$/.test(kk.value.trim())) {
            errors.push('Nomor KK harus terdiri dari tepat 16 angka.');
            kk.classList.add('invalid');
        }

        if (!/^[0-9+()\-\s]{8,20}$/.test(hp.value.trim())) {
            errors.push('Nomor HP harus berisi 8 sampai 20 karakter angka.');
            hp.classList.add('invalid');
        }

        requiredFields.forEach(function (name) {
            const field = form.elements[name];
            if (!field) return;

            if (field.type === 'file') {
                if (!field.files || !field.files.length) {
                    errors.push('Dokumen ' + (name === 'dokumen_ktp' ? 'KTP' : 'KK') + ' wajib diunggah.');
                    field.closest('.file-drop').classList.add('dragging');
                }
            } else if (!field.value.trim()) {
                field.classList.add('invalid');
                errors.push('Kolom ' + name.replaceAll('_', ' ') + ' wajib diisi.');
            }
        });

        form.querySelectorAll('input[type="file"]').forEach(function (field) {
            if (!field.files.length) return;

            if (field.files[0].size > 2 * 1024 * 1024) {
                errors.push('Ukuran ' + field.name.replaceAll('_', ' ') + ' melebihi 2 MB.');
            }
        });

        if (errors.length) {
            event.preventDefault();
            showErrors(errors);
            return;
        }

        submitBtn.disabled = true;
        submitBtn.querySelector('[data-label]').textContent = 'Mengirim Pengajuan...';
    });

    document.querySelectorAll('[data-confirm-leave]').forEach(function (link) {
        link.addEventListener('click', function (event) {
            const hasInput = Array.from(form.elements).some(function (field) {
                if (field.type === 'file') return field.files.length > 0;
                return field.name && field.value.trim() !== '';
            });

            if (hasInput && !confirm('Anda sudah mengisi formulir. Yakin ingin meninggalkan halaman ini?')) {
                event.preventDefault();
            }
        });
    });

    updateProgress();

    if (document.getElementById('serverAlert')) {
        document.getElementById('serverAlert').focus();
    }
})();
</script>

</body>
</html>
