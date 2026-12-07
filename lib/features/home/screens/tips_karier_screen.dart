import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';

class TipsKarierScreen extends StatefulWidget {
  const TipsKarierScreen({super.key});

  @override
  State<TipsKarierScreen> createState() => _TipsKarierScreenState();
}

class _TipsKarierScreenState extends State<TipsKarierScreen> {
  String _selectedCategory = 'Semua';

  static const List<String> _categories = <String>[
    'Semua',
    'Buat CV',
    'Wawancara',
    'Persiapan Kerja',
    'Platform Cofe Job',
  ];

  static const List<_CareerTipArticle> _articles = <_CareerTipArticle>[
    _CareerTipArticle(
      category: 'Buat CV',
      readTime: '3 mnt baca',
      title: 'Cara Menyusun CV Menarik untuk Posisi Barista & Kru Kafe',
      summary:
          'Pelajari struktur CV 1 halaman yang rapi, menonjolkan keahlian hospitality, dan siap diunggah dalam format PDF.',
      benefit:
          'Membantu pelamar membuat CV yang mudah dibaca pemilik kedai kopi sehingga peluang dipanggil wawancara lebih besar.',
      icon: Icons.description_outlined,
      accentColor: Color(0xFFB37E52),
      paragraphs: <String>[
        'Di industri kafe dan coffee shop, pemilik usaha biasanya meninjau CV secara cepat dalam 20–30 detik. Karena itu, pastikan CV kamu ringkas maksimal 1 halaman dengan tata letak bersih dan mudah dipindai.',
        'Susun urutan informasi dari bagian paling penting: Nama & kontak aktif (WhatsApp/Email), ringkasan singkat diri, pengalaman kerja atau organisasi terkait pelayanan, lalu daftar keterampilan utama.',
      ],
      keyPoints: <String>[
        'Gunakan format PDF dengan nama file profesional, misalnya CV_NamaLengkap.pdf.',
        'Cantumkan skill relevan seperti Espresso Extraction, Latte Art, POS Kasir, Food Hygiene, atau Customer Service.',
        'Jika belum berpengalaman kerja, tuliskan pengalaman magang, kepanitiaan, atau usaha mandiri.',
        'Pastikan foto profil rapi, pencahayaan jelas, dan latar belakang tidak ramai.',
      ],
    ),
    _CareerTipArticle(
      category: 'Wawancara',
      readTime: '4 mnt baca',
      title: 'Panduan Menghadapi Wawancara Kerja di Kedai Kopi',
      summary:
          'Kenali pertanyaan yang sering muncul saat interview kafe serta cara menjawab dengan percaya diri dan jujur.',
      benefit:
          'Mengurangi rasa gugup dan melatih pelamar menyampaikan nilai diri serta kesiapan kerja secara profesional.',
      icon: Icons.record_voice_over_outlined,
      accentColor: Color(0xFF936643),
      paragraphs: <String>[
        'Wawancara di kafe umumnya menilai dua hal utama: sikap ramah (hospitality) dan kesediaan belajar cepat. Pewawancara ingin melihat apakah kamu nyaman bekerja dalam tim saat jam ramai.',
        'Sebelum datang atau mengikuti wawancara online, pelajari profil kedai kopi tujuanmu lewat menu Perusahaan di Cofe Job agar kamu memahami karakter brand dan menunya.',
      ],
      keyPoints: <String>[
        'Siapkan jawaban untuk pertanyaan klasik: "Ceritakan tentang dirimu" dan "Kenapa tertarik bekerja di kafe ini?".',
        'Sampaikan ketersediaan jam kerja atau sistem shift secara jujur sejak awal.',
        'Berikan contoh nyata saat kamu menangani pelanggan, bekerja di bawah tekanan, atau menyelesaikan masalah tim.',
        'Gunakan pakaian rapi, sopan, dan datang 10–15 menit lebih awal.',
      ],
    ),
    _CareerTipArticle(
      category: 'Persiapan Kerja',
      readTime: '4 mnt baca',
      title: 'Persiapan Mental & Etika Sebelum Hari Pertama Masuk Kerja',
      summary:
          'Tips beradaptasi dengan ritme kerja F&B, manajemen waktu shift, standar kebersihan, dan komunikasi tim.',
      benefit:
          'Meningkatkan kesiapan mental dan etika kerja pelamar agar cepat beradaptasi saat diterima bekerja.',
      icon: Icons.coffee_maker_outlined,
      accentColor: Color(0xFF7B5E43),
      paragraphs: <String>[
        'Memasuki dunia kerja—terutama di bidang F&B dan kafe—menuntut kedisiplinan waktu, stamina, serta ketelitian menjaga standar kebersihan area bar dan pelayanan.',
        'Di minggu pertama, jangan ragu mencatat resep, SOP pembukaan/penutupan toko, serta alur kerja rekan setim agar proses adaptasimu berjalan mulus.',
      ],
      keyPoints: <String>[
        'Biasakan hadir lebih awal sebelum shift dimulai untuk persiapan area kerja.',
        'Jaga standar kebersihan diri (kuku pendek, rambut rapi, seragam bersih) selama bertugas.',
        'Biasakan komunikasi aktif seperti menyebut "permisi" atau "behind" saat bergerak di area bar yang padat.',
        'Terima masukan dari head barista atau supervisor dengan terbuka sebagai bekal berkembang.',
      ],
    ),
    _CareerTipArticle(
      category: 'Platform Cofe Job',
      readTime: '3 mnt baca',
      title: 'Maksimalkan Profil & Fitur Cofe Job agar Lamaran Cepat Dilirik',
      summary:
          'Optimalkan kelengkapan profil, filter lokasi lowongan, dan pemantauan status lamaran di platform Cofe Job.',
      benefit:
          'Memastikan pelamar memanfaatkan fitur Cofe Job secara tepat sehingga proses melamar lebih efektif dan terpantau.',
      icon: Icons.tips_and_updates_outlined,
      accentColor: Color(0xFFC49A6C),
      paragraphs: <String>[
        'Profil yang lengkap membantu pihak kafe menilai kesesuaian kandidat sebelum membuka berkas lampiran. Pastikan identitas pribadi, riwayat pendidikan, keahlian, dan pengalaman kerja sudah terisi lengkap.',
        'Gunakan juga kolom pencarian dan filter lokasi pada halaman Lowongan untuk memprioritaskan kedai yang jaraknya paling mudah dijangkau dari tempat tinggalmu.',
      ],
      keyPoints: <String>[
        'Perbarui ringkasan "Tentang Saya" dan daftar skill sesuai posisi yang sedang diincar.',
        'Gunakan filter Lokasi di halaman Lowongan untuk mencari kedai terdekat agar mobilitas kerja lebih hemat.',
        'Jawab pertanyaan perusahaan dengan lengkap saat mengisi formulir lamaran.',
        'Pantau progres lamaran secara berkala lewat tab Status Lamaran dan aktifkan notifikasi.',
      ],
    ),
    _CareerTipArticle(
      category: 'Buat CV',
      readTime: '3 mnt baca',
      title: 'Menonjolkan Potensi Diri Meski Belum Punya Pengalaman Barista',
      summary:
          'Strategi menyusun nilai tambah dari pengalaman organisasi, kerja paruh waktu, hingga minat di dunia kopi.',
      benefit:
          'Membantu pelamar pemula atau fresh graduate tetap tampil kompetitif saat melamar pekerjaan pertama.',
      icon: Icons.auto_awesome_outlined,
      accentColor: Color(0xFF835737),
      paragraphs: <String>[
        'Banyak kedai kopi membuka lowongan untuk posisi pemula atau trainee karena mereka mencari kandidat yang jujur, cekatan, dan mau dibimbing. Tidak memiliki pengalaman barista bukan penghalang utama.',
        'Fokuskan ceritamu pada kemampuan komunikasi, kecepatan belajar, ketelitian menghitung transaksi, dan antusiasme mempelajari kopi.',
      ],
      keyPoints: <String>[
        'Soroti pengalaman menjaga stan acara, organisasi sekolah/kampus, atau kegiatan pelayanan masyarakat.',
        'Sertakan sertifikat pelatihan singkat atau workshop kopi jika pernah mengikutinya.',
        'Tunjukkan komitmen kerja yang jelas, misalnya siap bekerja di akhir pekan atau sistem shift.',
      ],
    ),
    _CareerTipArticle(
      category: 'Wawancara',
      readTime: '3 mnt baca',
      title: 'Menghadapi Trial Shift: Apa Saja yang Dinilai oleh Kedai Kopi?',
      summary:
          'Persiapan menghadapi uji coba kerja singkat setelah lolos wawancara awal di kafe atau coffee shop.',
      benefit:
          'Membekali pelamar menghadapi tahap seleksi praktik agar tampil sigap, rapi, dan kooperatif.',
      icon: Icons.fact_check_outlined,
      accentColor: Color(0xFF69432C),
      paragraphs: <String>[
        'Setelah sesi wawancara, beberapa kafe mengundang kandidat untuk mengikuti trial shift selama beberapa jam guna melihat kecocokan kerja secara langsung di lapangan.',
        'Pada tahap ini, kamu tidak dituntut langsung sempurna menguasai mesin espresso, melainkan dinilai dari inisiatif, keramahan, dan kerapian kerja.',
      ],
      keyPoints: <String>[
        'Perhatikan instruksi mentor atau head barista dan ulangi poin penting untuk memastikan tidak salah paham.',
        'Jaga area kerja tetap bersih selama proses praktik berlangsung (clean as you go).',
        'Tunjukkan senyum yang tulus saat menyapa pelanggan dan ucapkan terima kasih.',
      ],
    ),
  ];

  List<_CareerTipArticle> get _filteredArticles {
    if (_selectedCategory == 'Semua') return _articles;
    return _articles
        .where((article) => article.category == _selectedCategory)
        .toList();
  }

  void _openArticleDetail(_CareerTipArticle article) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ArticleReaderSheet(article: article),
    );
  }

  @override
  Widget build(BuildContext context) {
    final articles = _filteredArticles;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Navbar Kapsul Konsisten (Perusahaan / Profile / Bantuan)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.brownLight,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 10,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.textMain,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Text(
                      'Tips Karier',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppColors.textMain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  _buildHeroBanner(),
                  const SizedBox(height: 16),
                  _buildCategoryFilter(),
                  const SizedBox(height: 16),
                  ...articles.map(
                    (article) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildArticleCard(article),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A3428),
            Color(0xFF6B4C3B),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.textMain.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Color(0xFFF6DFC2),
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tingkatkan Kesiapan Kariermu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Artikel seputar CV, wawancara, etika kerja, dan optimasi Cofe Job.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: const Color(0xFFF7EBDD).withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final bool isSelected = category == _selectedCategory;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = category);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brownDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brownDark
                      : AppColors.cardOutline.withValues(alpha: 0.8),
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textMain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArticleCard(_CareerTipArticle article) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openArticleDetail(article),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cardOutline.withValues(alpha: 0.65),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.textMain.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: article.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      article.category,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color.lerp(
                          article.accentColor,
                          AppColors.textMain,
                          0.45,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    article.readTime,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      article.icon,
                      size: 18,
                      color: AppColors.brownDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMain,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                article.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.8,
                  color: Color(0xFF6E584A),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      article.benefit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brownDark.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Baca',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brownDark,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: AppColors.brownDark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleReaderSheet extends StatelessWidget {
  final _CareerTipArticle article;

  const _ArticleReaderSheet({required this.article});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.52,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFFFCF8),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardOutline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: article.accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            article.category,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          article.readTime,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMain,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMain,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...article.paragraphs.map(
                      (paragraph) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          paragraph,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4F3B2F),
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Poin Penting untuk Diterapkan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...article.keyPoints.asMap().entries.map((entry) {
                      final int num = entry.key + 1;
                      final String point = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.cardOutline.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.brownLight
                                    .withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$num',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textMain,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                point,
                                style: const TextStyle(
                                  fontSize: 13.3,
                                  color: Color(0xFF4F3B2F),
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6EDE2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardOutline),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.coffee_rounded,
                            color: AppColors.brownDark,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Manfaat bagi Pelamar',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textMain,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  article.benefit,
                                  style: const TextStyle(
                                    fontSize: 12.8,
                                    color: Color(0xFF634D3F),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brownDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Selesai Membaca',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CareerTipArticle {
  final String category;
  final String readTime;
  final String title;
  final String summary;
  final String benefit;
  final IconData icon;
  final Color accentColor;
  final List<String> paragraphs;
  final List<String> keyPoints;

  const _CareerTipArticle({
    required this.category,
    required this.readTime,
    required this.title,
    required this.summary,
    required this.benefit,
    required this.icon,
    required this.accentColor,
    required this.paragraphs,
    required this.keyPoints,
  });
}
