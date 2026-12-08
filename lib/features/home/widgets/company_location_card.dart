import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/company_location_utils.dart';

class CompanyLocationCard extends StatefulWidget {
  final Map<String, dynamic> companyData;
  final bool isLoading;
  final TileProvider? tileProvider;

  const CompanyLocationCard({
    super.key,
    required this.companyData,
    this.isLoading = false,
    this.tileProvider,
  });

  @override
  State<CompanyLocationCard> createState() => _CompanyLocationCardState();
}

class _CompanyLocationCardState extends State<CompanyLocationCard> {
  static const _gradStart = AppColors.brownDark;
  static const _gradEnd = AppColors.textMain;
  static const double _defaultZoom = 17.0;

  final MapController _mapController = MapController();
  bool _showPopup = true;

  @override
  void didUpdateWidget(covariant CompanyLocationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCoords = getCompanyCoordinates(oldWidget.companyData);
    final newCoords = getCompanyCoordinates(widget.companyData);
    if (newCoords != null && newCoords != oldCoords) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(newCoords.toLatLng(), _defaultZoom);
        }
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _openFullscreenMap(
    BuildContext context,
    CompanyCoordinates coordinates,
    String companyName,
    String fullAddress,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullscreenCompanyMapScreen(
          coordinates: coordinates,
          companyName: companyName,
          fullAddress: fullAddress,
          tileProvider: widget.tileProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinates = getCompanyCoordinates(widget.companyData);
    final fullAddress = formatCompanyFullAddress(widget.companyData);
    final companyName =
        (widget.companyData['nama_perusahaan']?.toString().trim().isNotEmpty ??
                false)
            ? widget.companyData['nama_perusahaan'].toString().trim()
            : 'Lokasi kafe';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _gradStart.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_gradStart, _gradEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Lokasi Kafe',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _gradEnd,
                    ),
                  ),
                ),
                if (coordinates != null)
                  IconButton(
                    tooltip: 'Perbesar Peta',
                    icon: const Icon(
                      Icons.fullscreen_rounded,
                      color: _gradStart,
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => _openFullscreenMap(
                      context,
                      coordinates,
                      companyName,
                      fullAddress,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              fullAddress,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            if (coordinates != null) ...[
              _buildMapPreview(coordinates, companyName),
              const SizedBox(height: 10),
              Text(
                'Titik lokasi tersimpan: ${coordinates.format()}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else if (widget.isLoading) ...[
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EDE6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: _gradStart,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EDE6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Titik lokasi kafe belum tersedia. Peta akan ditampilkan setelah koordinat lokasi tersimpan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: _gradEnd,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview(CompanyCoordinates coordinates, String companyName) {
    final point = coordinates.toLatLng();

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 230,
        decoration: BoxDecoration(
          border: Border.all(
            color: _gradStart.withValues(alpha: 0.18),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: point,
                initialZoom: _defaultZoom,
                minZoom: 4,
                maxZoom: 19,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.cofe_job',
                  tileProvider: widget.tileProvider,
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 200,
                      height: 92,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => setState(() => _showPopup = !_showPopup),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_showPopup)
                              Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _gradStart.withValues(alpha: 0.25),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  companyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _gradEnd,
                                  ),
                                ),
                              ),
                            const Icon(
                              Icons.location_on_rounded,
                              color: Color(0xFFD32F2F),
                              size: 38,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Kontrol zoom & pusatkan ulang
            Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  _MapControlButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Perbesar',
                    onTap: () {
                      final camera = _mapController.camera;
                      _mapController.move(
                        camera.center,
                        (camera.zoom + 1).clamp(4.0, 19.0),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  _MapControlButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Perkecil',
                    onTap: () {
                      final camera = _mapController.camera;
                      _mapController.move(
                        camera.center,
                        (camera.zoom - 1).clamp(4.0, 19.0),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  _MapControlButton(
                    icon: Icons.my_location_rounded,
                    tooltip: 'Pusatkan ke lokasi kafe',
                    onTap: () => _mapController.move(point, _defaultZoom),
                  ),
                ],
              ),
            ),
            // Atribusi OpenStreetMap (sesuai standar Leaflet di web)
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: _gradEnd,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, size: 18, color: AppColors.textMain),
          ),
        ),
      ),
    );
  }
}

class _FullscreenCompanyMapScreen extends StatefulWidget {
  final CompanyCoordinates coordinates;
  final String companyName;
  final String fullAddress;
  final TileProvider? tileProvider;

  const _FullscreenCompanyMapScreen({
    required this.coordinates,
    required this.companyName,
    required this.fullAddress,
    this.tileProvider,
  });

  @override
  State<_FullscreenCompanyMapScreen> createState() =>
      _FullscreenCompanyMapScreenState();
}

class _FullscreenCompanyMapScreenState
    extends State<_FullscreenCompanyMapScreen> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final point = widget.coordinates.toLatLng();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.textMain,
        foregroundColor: Colors.white,
        title: Text(
          widget.companyName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: point,
              initialZoom: 17,
              minZoom: 4,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.cofe_job',
                tileProvider: widget.tileProvider,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 220,
                    height: 92,
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            widget.companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMain,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFFD32F2F),
                          size: 40,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.brownDark,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.fullAddress,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMain,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Koordinat: ${widget.coordinates.format()}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pusatkan',
                    icon: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.brownDark,
                    ),
                    onPressed: () => _mapController.move(point, 17),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
