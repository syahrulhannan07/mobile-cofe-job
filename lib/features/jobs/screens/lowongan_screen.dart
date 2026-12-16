// lib/features/jobs/screens/lowongan_screen.dart
import 'dart:convert';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/colors.dart';
import 'detail_lowongan_screen.dart';
import '../../../core/network/api_config.dart';
import '../../../core/services/bookmark_service.dart';
import '../../../core/utils/app_haptic.dart';
import '../../../core/widgets/app_page_route.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/shimmer_box.dart';
import '../../auth/widgets/loading_kopi.dart';

class LowonganScreen extends StatefulWidget {
  const LowonganScreen({super.key});

  @override
  State<LowonganScreen> createState() => _LowonganScreenState();
}

class _LowonganScreenState extends State<LowonganScreen> {
  List<dynamic> _allLowongan = []; // Data asli dari API
  List<dynamic> _filteredLowongan = []; // Data setelah difilter search bar
  bool _isLoading = true;
  String _errorMessage = "";
  String? _selectedLokasi;
  bool _lokasiMenuOpen = false;
  OverlayEntry? _lokasiOverlay;

  final LayerLink _lokasiLink = LayerLink();
  final TextEditingController _searchController = TextEditingController();
  late final ConfettiController _confettiController;
  int _savedCount = 0;

  @override
  void initState() {
    super.initState();
    _savedCount = BookmarkService.count;
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 900),
    );
    _fetchLowonganData();
  }

  @override
  void dispose() {
    _lokasiOverlay?.remove();
    _lokasiOverlay = null;
    _confettiController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleBookmark(dynamic item) async {
    final id = (item['id'] ?? '').toString();
    if (id.isEmpty) return;
    final saved = await BookmarkService.toggle(id);
    if (!mounted) return;
    AppHaptic.fire(saved ? AppHapticType.success : AppHapticType.light);
    setState(() => _savedCount = BookmarkService.count);
    if (saved) _confettiController.play();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Lowongan disimpan' : 'Lowongan dihapus dari simpanan',
        ),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==================== FUNGSI FETCH ALL DATA LOWONGAN ====================
  Future<void> _fetchLowonganData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.lowongan),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        dynamic rawData = jsonResponse['data'];
        List<dynamic> lowonganData = [];

        if (rawData is Map && rawData['data'] != null) {
          lowonganData = rawData['data'];
        } else if (rawData is List) {
          lowonganData = rawData;
        }

        final lokasiOptions = _locationsOf(lowonganData);
        if (_selectedLokasi != null &&
            !lokasiOptions.contains(_selectedLokasi)) {
          _selectedLokasi = null;
        }

        setState(() {
          _allLowongan = lowonganData;
          _filteredLowongan = _applyFilters(lowonganData);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              "Gagal memuat data dari server (${response.statusCode})";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Kesalahan koneksi: $e";
        _isLoading = false;
      });
    }
  }

  String _extractLokasi(dynamic item) {
    final direct = (item['lokasi'] ?? item['lokasi_kerja'] ?? '')
        .toString()
        .trim();
    if (direct.isNotEmpty) return direct;
    final perusahaan = item['perusahaan'];
    if (perusahaan is Map) {
      return (perusahaan['alamat_perusahaan'] ?? '').toString().trim();
    }
    return '';
  }

  List<String> _locationsOf(List<dynamic> items) {
    final set = <String>{};
    for (final item in items) {
      final lokasi = _extractLokasi(item);
      if (lokasi.isNotEmpty) set.add(lokasi);
    }
    final result = set.toList()..sort();
    return result;
  }

  List<dynamic> _applyFilters([List<dynamic>? source]) {
    final items = source ?? _allLowongan;
    final query = _searchController.text.trim().toLowerCase();

    return items.where((item) {
      final posisi = (item['posisi'] ?? '').toString().toLowerCase();
      final perusahaan = (item['perusahaan']?['nama_perusahaan'] ?? '')
          .toString()
          .toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          posisi.contains(query) ||
          perusahaan.contains(query);
      final matchesLokasi =
          _selectedLokasi == null || _extractLokasi(item) == _selectedLokasi;
      return matchesSearch && matchesLokasi;
    }).toList();
  }

  // ==================== FUNGSI FILTER SEARCH BAR ====================
  void _filterSearch(String query) {
    setState(() {
      _filteredLowongan = _applyFilters();
    });
  }

  void _selectLokasi(String? lokasi) {
    setState(() {
      _selectedLokasi = lokasi;
      _filteredLowongan = _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

            // 1. Header Halaman
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.brownLight,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (Navigator.canPop(context))
                    Positioned(
                      left: 0,
                      child: PressableScale(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.pop(context),
                        child: const CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 16,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 18,
                            color: AppColors.textMain,
                          ),
                        ),
                      ),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      "Lowongan",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.textMain,
                      ),
                    ),
                  ),
                  if (_savedCount > 0)
                    Positioned(
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bookmark_rounded,
                              size: 14,
                              color: AppColors.brownDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_savedCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brownDark,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                    ),
                  if (_savedCount > 0)
                    Positioned(
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bookmark_rounded,
                              size: 14,
                              color: AppColors.brownDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_savedCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brownDark,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSearchAndFilter(
                  !_isLoading && _errorMessage.isEmpty),
            ),
                const SizedBox(height: 16),
                Expanded(child: _buildMainContent()),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 20,
                emissionFrequency: 0.05,
                gravity: 0.25,
                maxBlastForce: 18,
                minBlastForce: 6,
                colors: const [
                  Color(0xFFC49A6C),
                  Color(0xFFF6DFC2),
                  Color(0xFF7B5E43),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Satu container: pencarian di kiri, filter lokasi di kanan
  Widget _buildSearchAndFilter(bool siap) {
    return CompositedTransformTarget(
      link: _lokasiLink,
      child: Container(
        height: 54,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.brownDark.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _filterSearch,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textMain),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  hintText: 'Cari posisi...',
                  hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.clear,
                              size: 18, color: Colors.grey),
                          onPressed: () {
                            AppHaptic.fire(AppHapticType.selection);
                            _searchController.clear();
                            _filterSearch('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            if (siap) _buildLokasiFilter(),
          ],
        ),
      ),
    );
  }

  Widget _buildLokasiFilter() {
    return Material(
      color: AppColors.brownLight,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () {
          AppHaptic.fire(AppHapticType.selection);
          FocusScope.of(context).unfocus();
          _toggleLokasiMenu(240);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 18, color: AppColors.textMain),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 80),
                  child: Text(
                    _selectedLokasi ?? 'Lokasi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _lokasiMenuOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_down_rounded,
                      size: 20, color: AppColors.textMain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleLokasiMenu(double width) {
    if (_lokasiMenuOpen) {
      _closeLokasiMenu();
    } else {
      _openLokasiMenu(width);
    }
  }

  void _openLokasiMenu(double width) {
    _lokasiOverlay?.remove();
    _lokasiOverlay = OverlayEntry(
      builder: (context) => _buildLokasiOverlay(width),
    );
    Overlay.of(context, rootOverlay: true).insert(_lokasiOverlay!);
    setState(() => _lokasiMenuOpen = true);
  }

  void _closeLokasiMenu() {
    if (_lokasiOverlay == null && !_lokasiMenuOpen) return;
    _lokasiOverlay?.remove();
    _lokasiOverlay = null;
    if (!mounted) {
      _lokasiMenuOpen = false;
      return;
    }
    setState(() => _lokasiMenuOpen = false);
  }

  Widget _buildLokasiOverlay(double width) {
    final options = _locationsOf(_allLowongan);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _closeLokasiMenu,
            child: const SizedBox.expand(),
          ),
        ),
        CompositedTransformFollower(
          link: _lokasiLink,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 6),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: width,
              constraints: const BoxConstraints(maxHeight: 288),
              decoration: BoxDecoration(
                color: const Color(0xFFF3EDE6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF818080)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Material(
                  color: const Color(0xFFF3EDE6),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: options.length + 1,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      thickness: 1,
                      color: const Color(0xFF818080).withValues(alpha: 0.2),
                    ),
                    itemBuilder: (context, index) {
                      final String? value = index == 0
                          ? null
                          : options[index - 1];
                      final String label =
                          index == 0 ? 'Semua Lokasi' : options[index - 1];

                      return InkWell(
                        onTap: () {
                          AppHaptic.fire(AppHapticType.selection);
                          _selectLokasi(value);
                          _closeLokasiMenu();
                        },
                        child: SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4B2E2B),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    if (_isLoading) {
      return Column(
        children: [
          const SizedBox(
            height: 220,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: LoadingKopi(
                pesan: 'Menyeduh Lowongan...',
                fullScreen: false,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildShimmerJobCard(),
              ),
            ),
          ),
        ],
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 50, color: Colors.grey),
            const SizedBox(height: 10),
            Text(_errorMessage, style: TextStyle(color: Colors.grey[600])),
            TextButton(
              onPressed: () {
                AppHaptic.fire(AppHapticType.medium);
                _fetchLowonganData();
              },
              child: const Text(
                "Coba Lagi",
                style: TextStyle(
                  color: AppColors.brownDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredLowongan.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchLowonganData,
        child: ListView(
          children: [
            const SizedBox(height: 100),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 46,
                    color: AppColors.brownLight.withValues(alpha: 0.9),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Tidak ada lowongan aktif ditemukan.",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 14),
                  PressableScale(
                    borderRadius: BorderRadius.circular(20),
                    haptic: AppHapticType.selection,
                    onTap: () {
                      _searchController.clear();
                      _selectLokasi(null);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brownLight.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Hapus Filter',
                        style: TextStyle(
                          color: AppColors.brownDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: const Duration(milliseconds: 320)).slideY(begin: 0.08, end: 0),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        AppHaptic.fire(AppHapticType.light);
        await _fetchLowonganData();
      },
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        itemCount: _filteredLowongan.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = _filteredLowongan[index];
          final perusahaan = item['perusahaan'] ?? {};
          final String? logoUrl = perusahaan['logo_perusahaan'];
          final id = (item['id'] ?? '').toString();
          final saved = BookmarkService.isSaved(id);
          final heroTag = 'job-logo-$id';

          final String gaji =
              item['gaji']?.toString() ?? "Gaji tidak dicantumkan";

          return Slidable(
            key: ValueKey(id.isEmpty ? 'job-$index' : id),
            endActionPane: ActionPane(
              motion: const BehindMotion(),
              extentRatio: 0.26,
              children: [
                SlidableAction(
                  onPressed: (_) => _toggleBookmark(item),
                  backgroundColor:
                      saved ? const Color(0xFFF3E3D2) : const Color(0xFF7B5E43),
                  foregroundColor: saved ? AppColors.brownDark : Colors.white,
                  icon: saved
                      ? Icons.bookmark_remove_rounded
                      : Icons.bookmark_add_rounded,
                  label: saved ? 'Hapus' : 'Simpan',
                  borderRadius: BorderRadius.circular(18),
                ),
              ],
            ),
            child: PressableScale(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                Navigator.push(
                  context,
                  appPageRoute(DetailLowonganScreen(lowongan: item)),
                );
              },
              child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brownDark.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: heroTag,
                        child: Container(
                          width: 52,
                          height: 52,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.brownLight.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: logoUrl != null && logoUrl.isNotEmpty
                              ? Image.network(
                                  logoUrl,
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const ShimmerBox(
                                      width: 52,
                                      height: 52,
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.coffee_rounded,
                                          color: AppColors.brownDark),
                                )
                              : const Icon(Icons.coffee_rounded,
                                  color: AppColors.brownDark),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['posisi'] ?? 'Posisi tidak ditentukan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textMain,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              perusahaan['nama_perusahaan'] ??
                                  'Perusahaan Rahasia',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12.5, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.brownDark),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    gaji,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.location_on_outlined,
                          item['lokasi'] ?? 'Indramayu'),
                      _infoChip(
                        Icons.calendar_today_outlined,
                        item['updated_at'] != null
                            ? 'Diperbarui ${item['updated_at'].toString().substring(0, 10)}'
                            : 'Aktif',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(
                duration: const Duration(milliseconds: 220),
                delay: Duration(milliseconds: 30 * (index > 8 ? 8 : index)),
              )
              .slideY(begin: 0.04, end: 0),
          );
        },
      ),
    );
  }

  Widget _buildShimmerJobCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerBox(width: 52, height: 52, borderRadius: BorderRadius.all(Radius.circular(16))),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(height: 14, width: 160),
                    SizedBox(height: 8),
                    ShimmerBox(height: 11, width: 110),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ShimmerBox(height: 14, width: 120),
          SizedBox(height: 10),
          Row(
            children: [
              ShimmerBox(height: 24, width: 90, borderRadius: BorderRadius.all(Radius.circular(20))),
              SizedBox(width: 8),
              ShimmerBox(height: 24, width: 110, borderRadius: BorderRadius.all(Radius.circular(20))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.brownLight.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.brownDark),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textMain),
            ),
          ),
        ],
      ),
    );
  }
}