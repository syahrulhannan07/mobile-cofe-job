import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/colors.dart';
import '../../../core/network/api_config.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // 🔥 IMPORT REPLACEMENT: Menggunakan FCM menggantikan Pusher
import 'dart:async';
import '../../application_status/screens/tracking_timeline_screen.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/widgets/loading_kopi.dart';
import '../../jobs/screens/detail_lowongan_screen.dart';
import 'profile_screen.dart';

class NotificationScreen extends StatefulWidget {
  /// Dipanggil setiap kali jumlah notif belum-dibaca berubah (misal: user klik notif).
  /// Beranda menggunakan ini untuk update badge secara real-time tanpa re-fetch.
  final void Function(int unreadCount)? onUnreadChanged;

  const NotificationScreen({super.key, this.onUnreadChanged});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage; 
  
  // StreamSubscription untuk mendengarkan real-time message stream FCM
  StreamSubscription<RemoteMessage>? _fcmSubscription;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    // 🔌 Membersihkan stream listener FCM saat keluar dari halaman agar tidak terjadi memory leak
    _fcmSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await _fetchNotifications();
    await _initFirebaseMessaging();
  }

  // 1. MENGAMBIL HISTORI NOTIFIKASI DARI REST API BACKEND
  Future<void> _fetchNotifications() async {
    try {
      String? token = await AuthService.ensureValidToken();

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          _errorMessage = "Sesi login tidak ditemukan. Silakan login kembali.";
          _isLoading = false;
        });
        return;
      }

      var response = await http.get(
        Uri.parse(ApiConfig.notificationsEndpoint),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 401) {
        final refreshed = await AuthService.refreshSessionToken();
        if (refreshed != null && refreshed.isNotEmpty) {
          response = await http.get(
            Uri.parse(ApiConfig.notificationsEndpoint),
            headers: {
              'Authorization': 'Bearer $refreshed',
              'Accept': 'application/json',
            },
          );
        }
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> rawList = data['data'] ?? [];
        
        // 🛡️ SOLUSI 1: Bersihkan duplikasi yang berasal dari Database Rest API
        final List<dynamic> uniqueList = [];
        final Set<String> seenFingerprints = {};

        for (var item in rawList) {
          String judul = item['judul'] ?? 'Pemberitahuan';
          String pesan = item['pesan'] ?? '';
          String fingerprint = "${judul}_$pesan".trim();

          if (!seenFingerprints.contains(fingerprint)) {
            seenFingerprints.add(fingerprint);
            uniqueList.add(item);
          }
        }

        setState(() {
          // Konversi ke modifiable Map agar field 'dibaca' bisa diubah secara lokal
          _notifications = uniqueList
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _errorMessage = null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Gagal memuat data server (Status: ${response.statusCode})";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Terjadi kesalahan koneksi internet.";
        _isLoading = false;
      });
    }
  }

  // 2. MENDENGARKAN REAL-TIME NOTIFIKASI MENGGUNAKAN FIREBASE CLOUD MESSAGING (FCM)
  Future<void> _initFirebaseMessaging() async {
    if (_errorMessage != null) return;

    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;

      // 🔐 Meminta Izin Notifikasi (Sangat Penting untuk Android 13+ dan iOS)
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint("🚫 [FCM]: Izin notifikasi ditolak oleh pengguna.");
        return;
      }

      // 📩 Menangkap Notifikasi Real-time saat aplikasi sedang menyala/aktif (Foreground)
      _fcmSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint("📩 [FCM Foreground]: Pesan masuk masuk dengan ID: ${message.messageId}");

        // Ekstraksi data payload dari Laravel Notification Framework yang dikirim via FCM
        String judulRealtime = 'Pemberitahuan Baru';
        String pesanRealtime = '';

        // Deteksi payload tipe "notification" bawaan atau tipe custom payload "data"
        if (message.notification != null) {
          judulRealtime = message.notification!.title ?? 'Pemberitahuan Baru';
          pesanRealtime = message.notification!.body ?? '';
        } else if (message.data.isNotEmpty) {
          judulRealtime = message.data['judul'] ?? message.data['title'] ?? 'Pemberitahuan Baru';
          pesanRealtime = message.data['pesan'] ?? message.data['message'] ?? '';
        }

        final String currentFingerprint = "${judulRealtime}_$pesanRealtime".trim();

        // 🛡️ SOLUSI 2: Cocokkan fingerprint data baru dengan data yang sudah tampil di layar (Anti-Double Binding)
        final bool isDuplicate = _notifications.any((notif) {
          String existingJudul = notif['judul'] ?? '';
          String existingPesan = notif['pesan'] ?? '';
          return "${existingJudul}_$existingPesan".trim() == currentFingerprint;
        });
        
        if (isDuplicate) {
          debugPrint("🛡️ [FCM Filter]: Berhasil memblokir data duplikat di layar UI: $judulRealtime");
          return; 
        }

        if (mounted) {
          _fetchNotifications();
        }
      });

    } catch (e) {
      debugPrint("❌ Error Exception FCM Initialization: $e");
    }
  }

  IconData _notificationIcon(Map<String, dynamic> notif) {
    final String url = (notif['url'] ?? '').toString().toLowerCase();
    final String teks =
        '${notif['judul'] ?? ''} ${notif['pesan'] ?? ''}'.toLowerCase();

    if (url.contains('status-lamaran')) {
      if (teks.contains('diterima') ||
          teks.contains('lolos') ||
          teks.contains('selamat')) {
        return Icons.check_circle_outline_rounded;
      }
      if (teks.contains('ditolak') || teks.contains('gagal')) {
        return Icons.cancel_outlined;
      }
      if (teks.contains('wawancara') || teks.contains('jadwal')) {
        return Icons.event_available_rounded;
      }
      if (teks.contains('review')) {
        return Icons.fact_check_outlined;
      }
      return Icons.assignment_turned_in_outlined;
    }

    if (url.contains('lowongan')) return Icons.work_outline_rounded;
    if (url.contains('profil')) return Icons.person_outline_rounded;

    if (teks.contains('wawancara') || teks.contains('jadwal')) {
      return Icons.event_available_rounded;
    }
    if (teks.contains('diterima') ||
        teks.contains('lolos') ||
        teks.contains('selamat')) {
      return Icons.check_circle_outline_rounded;
    }
    if (teks.contains('ditolak') || teks.contains('gagal')) {
      return Icons.cancel_outlined;
    }
    if (teks.contains('profil') ||
        teks.contains('password') ||
        teks.contains('email')) {
      return Icons.person_outline_rounded;
    }
    if (teks.contains('lowongan')) return Icons.work_outline_rounded;
    return Icons.notifications_none_rounded;
  }

  // Memformat jam dari ISO string → "HH:mm"
  String _formatTime(String? dateStr) {
    if (dateStr == null) return "Baru saja";
    try {
      final dateTime = DateTime.parse(dateStr).toLocal();
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return "Baru saja";
    }
  }

  // Menandai satu notifikasi sebagai sudah dibaca (lokal + API) lalu notify beranda
  Future<void> _markAsRead(int listIndex) async {
    final notif = _notifications[listIndex];
    if (notif['dibaca'] == true) return; // sudah dibaca, skip

    // 1. Update UI lokal dulu (optimistic) agar terasa responsif
    setState(() {
      _notifications[listIndex]['dibaca'] = true;
    });

    await _fetchNotifications();

    widget.onUnreadChanged?.call(
      _notifications.where((e) {
        return e['dibaca'] == false ||
              e['dibaca'] == 0;
      }).length,
    );

    // 3. Sinkronkan ke server (best-effort, tidak blokir UI)
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final id = notif['id']?.toString() ?? '';
      debugPrint('ID notif: $id');
      if (token == null || id.isEmpty) return;
      final response = await http.put(
        Uri.parse('${ApiConfig.notificationsCrudEndpoint}/$id/baca'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');
    } catch (e) {
      debugPrint('[Notif] Gagal mark-read ke server: $e');
    }
  }

  void _handleNotificationTap(int listIndex) {
    if (listIndex < 0 || listIndex >= _notifications.length) return;

    final notif = _notifications[listIndex];
    final url = (notif['url'] ?? '').toString().trim();

    _markAsRead(listIndex);

    if (url.isNotEmpty) {
      _routeNotification(url);
    }
  }

  Future<void> _routeNotification(String rawUrl) async {
    final Uri uri;
    try {
      uri = Uri.parse(rawUrl);
    } catch (_) {
      return;
    }

    final segments =
        uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (segments.isEmpty) return;

    if (segments.first == 'status-lamaran' && segments.length > 1) {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TrackingTimelineScreen(lamaranId: id),
        ),
      );
      return;
    }

    if (segments.first == 'lowongan' && segments.length > 1) {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      await _openLowongan(id);
      return;
    }

    if (segments.first == 'profil') {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    }
  }

  Future<void> _openLowongan(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse(ApiConfig.detailLowongan(id)),
        headers: {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final data = decoded['data'] ?? decoded;

        if (data is Map) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailLowonganScreen(lowongan: data),
            ),
          );
          return;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lowongan tidak tersedia atau sudah ditutup.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka detail lowongan. Periksa koneksi Anda.'),
        ),
      );
    }
  }

  // Menentukan label grup berdasarkan tanggal notifikasi
  String _groupLabel(String? dateStr) {
    if (dateStr == null) return "Sebelumnya";
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final notifDay = DateTime(dt.year, dt.month, dt.day);
      if (notifDay == today) return "Hari Ini";
      if (notifDay == yesterday) return "Kemarin";
      // Format tanggal lama: "Senin, 02 Juni 2025"
      const List<String> dayNames = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
      const List<String> monthNames = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
      final dayName = dayNames[dt.weekday - 1];
      final monthName = monthNames[dt.month - 1];
      return "$dayName, ${dt.day.toString().padLeft(2, '0')} $monthName ${dt.year}";
    } catch (_) {
      return "Sebelumnya";
    }
  }

  // Mengelompokkan notifikasi berdasarkan label tanggal
  List<Map<String, dynamic>> _buildGroupedItems(List<dynamic> notifications) {
    final List<Map<String, dynamic>> grouped = [];
    String? lastLabel;
    for (int i = 0; i < notifications.length; i++) {
      final notif = notifications[i] as Map<String, dynamic>;
      final label = _groupLabel(notif['dibuat_pada'] ?? notif['created_at']);
      if (label != lastLabel) {
        grouped.add({'_isHeader': true, '_label': label});
        lastLabel = label;
      }
      // Simpan _originalIndex agar GestureDetector bisa langsung panggil _markAsRead(i)
      // tanpa perlu cari ulang via indexOf (yang rawan bug karena Map identity)
      grouped.add({'_isHeader': false, '_originalIndex': i, ...notif});
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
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
                      "Notifikasi",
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
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const LoadingKopi(pesan: 'Menyeduh Notifikasi...')
                  : _errorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFDECEB),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.wifi_off_rounded,
                                    size: 48,
                                    color: Colors.redAccent,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: 160,
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: _loadInitialData,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF422E26),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text(
                                      "Coba Lagi",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchNotifications,
                          color: const Color(0xFF422E26),
                          child: _notifications.isEmpty
                              ? ListView(
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.25,
                                    ),
                                    Center(
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(20),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.notifications_none_rounded,
                                              size: 64,
                                              color: Colors.grey.shade400,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            "Belum Ada Notifikasi",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF422E26),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "Info lowongan & lamaran terbaru Anda akan muncul di sini.",
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : Builder(
                                  builder: (context) {
                                    final grouped =
                                        _buildGroupedItems(_notifications);
                                    return ListView.builder(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 16,
                                      ),
                                      itemCount: grouped.length,
                                      itemBuilder: (context, index) {
                                        final item = grouped[index];

                                        // ── Header Grup (Hari Ini / Kemarin / Tanggal) ──
                                        if (item['_isHeader'] == true) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                              bottom: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF422E26),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      20,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    item['_label'] as String,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Divider(
                                                    color: Colors.grey.shade300,
                                                    thickness: 1,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }

                                        // ── Item Notifikasi ──
                                        final notif = item;
                                        final String displayJudul =
                                            notif['judul'] ?? 'Pemberitahuan';
                                        final String displayPesan =
                                            notif['pesan'] ??
                                                'Detail pemberitahuan.';
                                        final bool dibaca =
                                            notif['dibaca'] ?? true;
                                        final String waktu = _formatTime(
                                          notif['dibuat_pada'] ??
                                              notif['created_at'],
                                        );

                                        // Ambil indeks asli dari _notifications yang sudah disimpan saat build grouped
                                        final int realIndex =
                                            item['_originalIndex'] as int? ??
                                                -1;

                                        return GestureDetector(
                                          onTap: () {
                                            _handleNotificationTap(realIndex);
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(
                                                    alpha: 0.03,
                                                  ),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: Container(
                                                color: dibaca
                                                    ? Colors.white
                                                    : const Color(0xFFFFFBEF),
                                                padding:
                                                    const EdgeInsets.all(16),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                        10,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: dibaca
                                                            ? const Color(
                                                                0xFFF5F5F5,
                                                              )
                                                            : const Color(
                                                                0xFFFFF4E6,
                                                              ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        _notificationIcon(notif),
                                                        size: 20,
                                                        color: dibaca
                                                            ? Colors.grey
                                                            : const Color(
                                                                0xFFF0B85E,
                                                              ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 14),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  displayJudul,
                                                                  style:
                                                                      TextStyle(
                                                                    fontWeight: dibaca
                                                                        ? FontWeight
                                                                            .w600
                                                                        : FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        14,
                                                                    color:
                                                                        const Color(
                                                                      0xFF422E26,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              // Tampilkan jam (HH:mm) di kanan atas tiap notif
                                                              Text(
                                                                waktu,
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors
                                                                      .grey
                                                                      .shade400,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            height: 6,
                                                          ),
                                                          Text(
                                                            displayPesan,
                                                            style: TextStyle(
                                                              fontSize: 13,
                                                              color: dibaca
                                                                  ? Colors
                                                                      .black54
                                                                  : Colors
                                                                      .black87,
                                                              height: 1.3,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (!dibaca)
                                                      Container(
                                                        margin:
                                                            const EdgeInsets.only(
                                                          left: 8,
                                                          top: 4,
                                                        ),
                                                        width: 8,
                                                        height: 8,
                                                        decoration:
                                                            const BoxDecoration(
                                                          color:
                                                              Color(0xFFF0B85E),
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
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
}