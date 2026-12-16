// lib/features/application_status/screens/status_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/colors.dart';
import '../../../core/network/api_config.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/services/auth_service.dart';
import 'tracking_timeline_screen.dart';
import '../../auth/widgets/loading_kopi.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  String selectedStatus = "Semua";
  String kataKunci = "";
  List<dynamic> dataLamaran = [];
  bool _isLoading = true;
  bool _isSessionExpired = false;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDataLamaran();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchDataLamaran({bool isRetry = false}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _isSessionExpired = false;
      _errorMessage = null;
    });

    try {
      String? token = await AuthService.ensureValidToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isSessionExpired = true;
          _errorMessage = "Sesi Anda telah berakhir. Silakan login kembali.";
          _isLoading = false;
        });
        return;
      }

      debugPrint("=== FETCHING RIWAYAT LAMARAN ===");
      debugPrint("URL: ${ApiConfig.riwayatLamaran}");

      var response = await http.get(
        Uri.parse(ApiConfig.riwayatLamaran),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 401 && !isRetry) {
        final refreshed = await AuthService.refreshSessionToken();
        if (refreshed != null && refreshed.isNotEmpty) {
          response = await http.get(
            Uri.parse(ApiConfig.riwayatLamaran),
            headers: {
              "Accept": "application/json",
              "Authorization": "Bearer $refreshed",
            },
          );
        }
      }

      debugPrint("Response Status Code: ${response.statusCode}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        if (resData['status'] == 'success') {
          setState(() {
            dataLamaran = resData['data'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = "Gagal memuat data lamaran dari server.";
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 401) {
        setState(() {
          _isSessionExpired = true;
          _errorMessage = "Sesi Anda telah berakhir. Silakan login kembali.";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              "Gagal memuat data (Server Error: ${response.statusCode}).";
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching data lamaran: $e");
      setState(() {
        _errorMessage =
            "Terjadi kesalahan koneksi internet atau internal sistem.";
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case "DIPROSES":
        return Colors.orange;
      case "DALAM REVIEW":
        return Colors.amber;
      case "DITOLAK":
        return Colors.redAccent;
      case "DITERIMA":
        return Colors.green;
      case "WAWANCARA":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _buildLogoUrl(String? raw) {
    if (raw == null) return '';
    String s = raw.trim().replaceAll(RegExp(r'[\r\n\t]+'), '');
    if (s.isEmpty) return '';

    if (s.startsWith('http://') || s.startsWith('https://')) return s;

    String base = ApiConfig.baseUrl.trim();
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    final storageRoot = base.replaceFirst(RegExp(r'(/api(/v\d+)?)$'), '');

    if (s.startsWith('/')) return '$storageRoot$s';
    if (s.contains('storage/')) return '$storageRoot/$s';
    return '$storageRoot/storage/$s';
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> dataTerpilih = dataLamaran.where((item) {
      String posisi = (item['posisi'] ?? 'Posisi Tidak Diketahui')
          .toString()
          .toLowerCase();
      String namaPerusahaan =
          (item['nama_perusahaan'] ??
                  item['nama_kafe'] ??
                  'Kafe Tidak Diketahui')
              .toString()
              .toLowerCase();
      String statusItem =
          (item['status_saat_ini'] ?? item['status'] ?? 'Diproses')
              .toString()
              .toLowerCase();

      bool cocokStatus =
          selectedStatus == "Semua" ||
          statusItem == selectedStatus.toLowerCase() ||
          (selectedStatus == "Wawancara" && statusItem.contains("wawancara"));

      bool cocokTeks =
          posisi.contains(kataKunci.toLowerCase()) ||
          namaPerusahaan.contains(kataKunci.toLowerCase());

      return cocokStatus && cocokTeks;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.brownLight,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "Status Lamaran",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textMain,
                ),
              ),
            ),

            _buildSearchBar(),
            _buildStatusTabs(),

            Expanded(
              child: _isLoading
                  ? const LoadingKopi(pesan: 'Menyeduh Status...')
                  : _errorMessage != null
                  ? _buildErrorState(_errorMessage!)
                  : dataTerpilih.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _fetchDataLamaran,
                      color: const Color(0xFFF0B85E),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: dataTerpilih.length,
                        itemBuilder: (context, index) {
                          final item = dataTerpilih[index];
                          final int lamaranId =
                              item['id'] ??
                              item['id_lamaran'] ??
                              item['lamaran_id'] ??
                              item['id_pendaftaran'] ??
                              0;

                          // ─── LOGIKA LOGO PERUSAHAAN ───────────────────────
                          // Debug: cetak semua key yang ada di response item
                          debugPrint(
                            "=== [Status] Item keys: ${item.keys.toList()} ===",
                          );
                          debugPrint("=== [Status] Item data: $item ===");

                          // Coba semua kemungkinan field key logo dari backend
                          final logoCandidates = [
                            item['logo_kafe'], // website pakai ini
                            item['logo_perusahaan'], // fallback 1
                            item['logo'], // fallback 2
                            item['foto_kafe'], // fallback 3
                            item['foto_perusahaan'], // fallback 4
                            item['perusahaan']?['logo_perusahaan'], // nested
                            item['kafe']?['logo_kafe'], // nested fallback
                          ];

                          String? rawLogo;
                          for (final candidate in logoCandidates) {
                            final value = candidate?.toString().trim();
                            if (value != null && value.isNotEmpty) {
                              rawLogo = value;
                              break;
                            }
                          }

                          debugPrint(
                            "=== [Status] Raw logo value: $rawLogo ===",
                          );

                          final String finalLogoUrl = _buildLogoUrl(rawLogo);

                          debugPrint(
                            "=== [Status] Final logo URL: $finalLogoUrl ===",
                          );

                          // ─── FORMAT TANGGAL (seperti website) ────────────
                          String rawTanggal =
                              item['dibuat_pada'] ??
                              item['tanggal_kirim'] ??
                              item['created_at'] ??
                              '';
                          String displayTanggal = 'Tanggal tidak tersedia';
                          if (rawTanggal.isNotEmpty) {
                            try {
                              final dt = DateTime.parse(rawTanggal).toLocal();
                              const bulan = [
                                '',
                                'Januari',
                                'Februari',
                                'Maret',
                                'April',
                                'Mei',
                                'Juni',
                                'Juli',
                                'Agustus',
                                'September',
                                'Oktober',
                                'November',
                                'Desember',
                              ];
                              displayTanggal =
                                  '${dt.day} ${bulan[dt.month]} ${dt.year}';
                            } catch (_) {
                              displayTanggal = rawTanggal;
                            }
                          }
                          return _buildStatusCard(
                            context,
                            jobTitle:
                                item['posisi'] ?? 'Posisi Tidak Diketahui',
                            companyName:
                                item['nama_kafe'] ??
                                item['nama_perusahaan'] ??
                                'Kafe Tidak Diketahui',
                            logoUrl: finalLogoUrl,
                            date: displayTanggal,
                            status:
                                item['status_saat_ini'] ??
                                item['status'] ??
                                'Diproses',
                            id: lamaranId,
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            kataKunci = value;
          });
        },
        decoration: const InputDecoration(
          hintText: "Cari posisi atau nama kafe...",
          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
          border: InputBorder.none,
          icon: Icon(Icons.search, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildStatusTabs() {
    List<String> tabs = [
      "Semua",
      "Diproses",
      "Wawancara",
      "Diterima",
      "Ditolak",
    ];
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          bool isActive =
              selectedStatus.toUpperCase() == tabs[index].toUpperCase();
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedStatus = tabs[index];
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 25),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isActive ? AppColors.brownDark : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tabs[index].toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isActive ? AppColors.brownDark : Colors.grey,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text(
            kataKunci.isNotEmpty
                ? "Tidak menemukan hasil untuk '$kataKunci'"
                : "Tidak ada riwayat lamaran dengan status $selectedStatus",
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.redAccent),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            if (_isSessionExpired)
              ElevatedButton.icon(
                onPressed: () async {
                  await AuthService.clearSession(signOutFirebase: true);
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brownDark,
                ),
                icon: const Icon(Icons.login_rounded, color: Colors.white),
                label: const Text(
                  "Login Kembali",
                  style: TextStyle(color: Colors.white),
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _fetchDataLamaran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF0B85E),
                ),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text(
                  "Coba Lagi",
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context, {
    required String jobTitle,
    required String companyName,
    required String? logoUrl,
    required String date,
    required String status,
    required int id,
  }) {
    Color statusColor = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brownDark,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: logoUrl != null && logoUrl.isNotEmpty
                    ? _CompanyLogo(url: logoUrl)
                    : const Icon(
                        Icons.business_rounded,
                        color: Colors.white70,
                        size: 26,
                      ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jobTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      companyName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      "Dikirim pada $date",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  debugPrint("Navigating to detail with Lamaran ID: $id");
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          TrackingTimelineScreen(lamaranId: id),
                    ),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      "Lihat Detail",
                      style: TextStyle(
                        color: AppColors.brownLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppColors.brownLight,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompanyLogo extends StatefulWidget {
  const _CompanyLogo({required this.url});

  final String url;

  @override
  State<_CompanyLogo> createState() => _CompanyLogoState();
}

class _CompanyLogoState extends State<_CompanyLogo> {
  int _retryCount = 0;
  bool _autoRetried = false;

  void _retry() {
    if (mounted) setState(() => _retryCount++);
  }

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.network(
        widget.url,
        key: ValueKey(_retryCount),
        fit: BoxFit.cover,
        width: 50,
        height: 50,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white.withValues(alpha: 0.6),
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
            "=== [Status] Logo gagal dimuat: ${widget.url} — Error: $error ===",
          );
          if (!_autoRetried) {
            _autoRetried = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Future.delayed(const Duration(milliseconds: 600), () {
                if (mounted) _retry();
              });
            });
          }
          return Semantics(
            button: true,
            label: 'Muat ulang logo',
            child: GestureDetector(
              onTap: _retry,
              child: const Icon(
                Icons.business_rounded,
                color: Colors.white70,
                size: 26,
              ),
            ),
          );
        },
      ),
    );
  }
}