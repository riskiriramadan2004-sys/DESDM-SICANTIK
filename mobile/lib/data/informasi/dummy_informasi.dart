
import '../../models/informasi/category_model.dart';
import '../../models/informasi/information_model.dart';

/// DATA DUMMY INFORMASI ESDM
/// Seluruh data di bawah hanya untuk simulasi tampilan Flutter.
/// Tidak dikirim atau disimpan ke database Laravel.

final List<CategoryModel> dummyCategories = [
  const CategoryModel(
    id: 1,
    name: 'Energi Terbarukan',
    slug: 'energi-terbarukan',
  ),
  const CategoryModel(
    id: 2,
    name: 'Energi dan Kelistrikan',
    slug: 'energi-dan-kelistrikan',
  ),
  const CategoryModel(
    id: 3,
    name: 'Pertambangan',
    slug: 'pertambangan',
  ),
  const CategoryModel(
    id: 4,
    name: 'Geologi',
    slug: 'geologi',
  ),
  const CategoryModel(
    id: 5,
    name: 'Pengumuman',
    slug: 'pengumuman',
  ),
  const CategoryModel(
    id: 6,
    name: 'Kegiatan ESDM',
    slug: 'kegiatan-esdm',
  ),
];

final List<InformationModel> dummyInformation = [
  InformationModel(
    id: 1,
    categoryId: 1,
    title: 'Pengembangan Potensi Energi Terbarukan di Sulawesi Tengah',
    slug: 'pengembangan-potensi-energi-terbarukan-sulawesi-tengah',
    excerpt:
        'Potensi energi surya, air, dan sumber energi terbarukan lainnya '
        'menjadi bagian penting dalam mendukung pengembangan energi '
        'berkelanjutan di Sulawesi Tengah.',
    content: '''
Pengembangan energi terbarukan merupakan salah satu upaya untuk mendukung ketahanan energi serta mendorong pemanfaatan sumber daya alam secara berkelanjutan. Sulawesi Tengah memiliki potensi sumber energi terbarukan yang dapat dikembangkan, antara lain energi surya, tenaga air, dan sumber energi alternatif lainnya.

Pemanfaatan potensi tersebut memerlukan perencanaan yang terarah, kajian teknis, serta dukungan berbagai pihak. Pengembangan energi terbarukan diharapkan dapat memperluas akses energi, meningkatkan efisiensi pemanfaatan sumber daya, dan mendukung pembangunan daerah.

Melalui penyampaian informasi ini, masyarakat diharapkan dapat mengenal potensi energi terbarukan serta memahami pentingnya penggunaan energi yang lebih bersih dan berkelanjutan.
''',
    image: 'https://images.unsplash.com/photo-1509391366360-2e959784a276',
    publishedAt: DateTime(2026, 11, 20),
    status: 'published',
    category: dummyCategories[0],
  ),

  InformationModel(
    id: 2,
    categoryId: 2,
    title: 'Peningkatan Keandalan Infrastruktur Kelistrikan',
    slug: 'peningkatan-keandalan-infrastruktur-kelistrikan',
    excerpt:
        'Keandalan infrastruktur kelistrikan menjadi salah satu faktor '
        'penting dalam mendukung aktivitas masyarakat dan pertumbuhan '
        'perekonomian daerah.',
    content: '''
Infrastruktur kelistrikan memiliki peran strategis dalam menunjang pelayanan publik, kegiatan ekonomi, pendidikan, kesehatan, serta berbagai aktivitas masyarakat. Ketersediaan pasokan listrik yang andal menjadi salah satu unsur penting dalam mendukung pembangunan wilayah.

Peningkatan keandalan sistem kelistrikan membutuhkan pemeliharaan jaringan, pengawasan infrastruktur, serta koordinasi antara instansi terkait dan penyedia layanan tenaga listrik. Upaya tersebut dilakukan untuk mendukung kontinuitas pasokan listrik dan meningkatkan kualitas pelayanan kepada masyarakat.

Masyarakat juga diimbau untuk menggunakan energi listrik secara bijak serta memperhatikan aspek keselamatan dalam pemanfaatannya.
''',
    image: 'https://images.unsplash.com/photo-1473341304170-971dccb5ac1e',
    publishedAt: DateTime(2026, 11, 18),
    status: 'published',
    category: dummyCategories[1],
  ),

  InformationModel(
    id: 3,
    categoryId: 3,
    title: 'Pengawasan dan Pembinaan Kegiatan Pertambangan',
    slug: 'pengawasan-dan-pembinaan-kegiatan-pertambangan',
    excerpt:
        'Pengawasan kegiatan pertambangan diperlukan untuk mendorong '
        'pelaksanaan usaha pertambangan yang tertib, aman, dan '
        'memperhatikan ketentuan lingkungan.',
    content: '''
Kegiatan usaha pertambangan merupakan salah satu sektor yang memiliki kontribusi terhadap perekonomian daerah. Dalam pelaksanaannya, kegiatan pertambangan perlu memperhatikan ketentuan peraturan perundang-undangan, keselamatan kerja, serta perlindungan lingkungan hidup.

Pengawasan dan pembinaan dilakukan untuk mendorong pelaku usaha menjalankan kegiatan pertambangan sesuai dengan ketentuan yang berlaku. Aspek yang menjadi perhatian meliputi kepatuhan perizinan, penerapan kaidah teknik pertambangan yang baik, pengelolaan lingkungan, dan pelaksanaan kewajiban reklamasi.

Melalui pengawasan yang berkelanjutan, diharapkan pengelolaan sumber daya mineral dapat memberikan manfaat secara optimal dengan tetap memperhatikan prinsip keberlanjutan.
''',
    image: 'https://images.unsplash.com/photo-1516937941344-00b4e0337589',
    publishedAt: DateTime(2026, 11, 15),
    status: 'published',
    category: dummyCategories[2],
  ),

  InformationModel(
    id: 4,
    categoryId: 4,
    title: 'Informasi Potensi Geologi dan Sumber Daya Mineral Sulawesi Tengah',
    slug: 'potensi-geologi-dan-sumber-daya-mineral-sulawesi-tengah',
    excerpt:
        'Informasi geologi menjadi salah satu dasar dalam memahami '
        'karakteristik wilayah serta potensi sumber daya mineral '
        'yang dimiliki Sulawesi Tengah.',
    content: '''
Kondisi geologi suatu wilayah memberikan informasi penting mengenai karakteristik batuan, struktur geologi, potensi sumber daya mineral, serta kondisi kebumian lainnya. Informasi tersebut dapat digunakan sebagai salah satu bahan pertimbangan dalam perencanaan pembangunan dan pengelolaan sumber daya alam.

Sulawesi Tengah memiliki kondisi geologi yang beragam dan menyimpan potensi sumber daya mineral. Pemahaman terhadap kondisi geologi memerlukan kegiatan inventarisasi, pemetaan, penelitian, serta pengolahan data yang dilakukan secara sistematis.

Penyediaan informasi geologi diharapkan dapat meningkatkan pemahaman masyarakat dan mendukung pengelolaan potensi sumber daya alam secara bertanggung jawab.
''',
    image: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b',
    publishedAt: DateTime(2026, 11, 12),
    status: 'published',
    category: dummyCategories[3],
  ),

  InformationModel(
    id: 5,
    categoryId: 5,
    title: 'Informasi Jadwal Pelayanan Publik ESDM',
    slug: 'informasi-jadwal-pelayanan-publik-esdm',
    excerpt:
        'Masyarakat dapat memperoleh informasi mengenai pelayanan '
        'publik di lingkungan sektor energi dan sumber daya mineral '
        'melalui kanal informasi yang tersedia.',
    content: '''
Pelayanan publik merupakan bagian penting dari penyelenggaraan pemerintahan yang berorientasi pada kebutuhan masyarakat. Penyampaian informasi pelayanan bertujuan membantu masyarakat memperoleh penjelasan mengenai prosedur, persyaratan, serta mekanisme layanan yang tersedia.

Masyarakat diharapkan dapat mempersiapkan dokumen dan persyaratan yang diperlukan sebelum mengakses layanan. Informasi mengenai jadwal, prosedur, dan ketentuan pelayanan dapat disesuaikan dengan pengumuman resmi dari instansi penyelenggara.

Untuk memperoleh informasi yang akurat, masyarakat disarankan menggunakan kanal komunikasi dan informasi resmi instansi terkait.
''',
    image: 'https://images.unsplash.com/photo-1497366754035-f200968a6e72',
    publishedAt: DateTime(2026, 11, 10),
    status: 'published',
    category: dummyCategories[4],
  ),

  InformationModel(
    id: 6,
    categoryId: 6,
    title: 'Monitoring Infrastruktur Energi di Wilayah Sulawesi Tengah',
    slug: 'monitoring-infrastruktur-energi-sulawesi-tengah',
    excerpt:
        'Monitoring infrastruktur energi menjadi salah satu langkah '
        'untuk memperoleh gambaran kondisi sarana dan prasarana '
        'energi di wilayah Sulawesi Tengah.',
    content: '''
Monitoring infrastruktur energi merupakan kegiatan yang bertujuan memperoleh informasi mengenai kondisi sarana dan prasarana pada sektor energi dan sumber daya mineral. Kegiatan ini dapat mencakup pengamatan kondisi fasilitas, pencatatan perkembangan, serta identifikasi kebutuhan pemeliharaan.

Data hasil monitoring dapat menjadi bahan evaluasi dalam mendukung perencanaan dan pengambilan keputusan. Koordinasi dengan pihak terkait juga diperlukan agar pengelolaan infrastruktur dapat berjalan secara efektif dan sesuai dengan ketentuan.

Melalui kegiatan monitoring yang terarah, diharapkan kondisi infrastruktur energi dapat terpantau dengan baik sehingga mendukung keberlanjutan pelayanan dan pembangunan daerah.
''',
    image: 'https://images.unsplash.com/photo-1473341304170-971dccb5ac1e',
    publishedAt: DateTime(2026, 11, 8),
    status: 'published',
    category: dummyCategories[5],
  ),
];
