import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';

/// Interactive dark-themed map built on `flutter_map` with a custom-painted
/// navy/purple grid backdrop so it remains usable and polished offline.
class InteractiveMapView extends StatefulWidget {
  /// Global switch allowing headless tests to disable HTTP map tiles.
  static bool enableNetworkTiles = true;

  const InteractiveMapView({
    super.key,
    required this.latitude,
    required this.longitude,
    this.locationLabel,
    this.height = 220,
    this.allowSelection = false,
    this.onLocationPicked,
    this.sightings = const [],
    this.alertRadiusMeters = 800,
    this.showTiles = true,
  });

  final double latitude;
  final double longitude;
  final String? locationLabel;
  final double height;
  final bool allowSelection;
  final ValueChanged<LatLng>? onLocationPicked;
  final List<SightingTip> sightings;
  final double alertRadiusMeters;
  final bool showTiles;

  @override
  State<InteractiveMapView> createState() => _InteractiveMapViewState();
}

class _InteractiveMapViewState extends State<InteractiveMapView> {
  final MapController _mapController = MapController();
  double _zoom = 14.0;

  @override
  void didUpdateWidget(covariant InteractiveMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.latitude - widget.latitude).abs() > 0.0001 ||
        (oldWidget.longitude - widget.longitude).abs() > 0.0001) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(LatLng(widget.latitude, widget.longitude), _zoom);
        } catch (_) {
          // Ignore if map controller is not attached yet.
        }
      });
    }
  }

  void _changeZoom(double delta) {
    setState(() {
      _zoom = (_zoom + delta).clamp(10.0, 18.0);
    });
    try {
      _mapController.move(LatLng(widget.latitude, widget.longitude), _zoom);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final center = LatLng(widget.latitude, widget.longitude);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: ShishoraColors.navySurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ShishoraColors.purpleBorder),
        ),
        child: Stack(
          children: [
            // Styled offline fallback street-grid & radar backdrop
            const Positioned.fill(
              child: CustomPaint(painter: _FallbackMapPainter()),
            ),
            // Live interactive flutter_map layer
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: _zoom,
                backgroundColor: Colors.transparent,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onTap: widget.allowSelection
                    ? (_, point) => widget.onLocationPicked?.call(point)
                    : null,
              ),
              children: [
                if (widget.showTiles && InteractiveMapView.enableNetworkTiles)
                  TileLayer(
                    urlTemplate:
                        'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.shishora.app',
                    errorTileCallback: (_, _, _) {},
                  ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: center,
                      radius: widget.alertRadiusMeters,
                      useRadiusInMeter: true,
                      color: ShishoraColors.orange.withValues(alpha: 0.14),
                      borderColor: ShishoraColors.orange.withValues(alpha: 0.65),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    // Sighting tip pins
                    for (final tip in widget.sightings)
                      Marker(
                        point: LatLng(tip.latitude, tip.longitude),
                        width: 34,
                        height: 34,
                        child: Tooltip(
                          message: 'Sighting: ${tip.locationLabel}',
                          child: Container(
                            decoration: BoxDecoration(
                              color: ShishoraColors.verified,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ShishoraColors.white,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: ShishoraColors.verified.withValues(
                                    alpha: 0.45,
                                  ),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.visibility_rounded,
                              color: ShishoraColors.navyBackground,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    // Primary last-seen / selected beacon pin
                    Marker(
                      point: center,
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: ShishoraColors.orange.withValues(
                                alpha: 0.25,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: ShishoraColors.orange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ShishoraColors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: ShishoraColors.orange.withValues(
                                    alpha: 0.55,
                                  ),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: ShishoraColors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Top label badge
            Positioned(
              left: 12,
              top: 12,
              right: 58,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ShishoraColors.navyBackground.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ShishoraColors.purpleBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.my_location_rounded,
                      size: 14,
                      color: ShishoraColors.orange,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        widget.locationLabel ??
                            '${widget.latitude.toStringAsFixed(4)}, ${widget.longitude.toStringAsFixed(4)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ShishoraColors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Zoom controls
            Positioned(
              right: 10,
              top: 10,
              child: Column(
                children: [
                  _MapControlButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Zoom in',
                    onTap: () => _changeZoom(1),
                  ),
                  const SizedBox(height: 6),
                  _MapControlButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Zoom out',
                    onTap: () => _changeZoom(-1),
                  ),
                ],
              ),
            ),
            // Bottom helper pill
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ShishoraColors.deepPurple.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: ShishoraColors.purpleBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.allowSelection
                          ? Icons.touch_app_rounded
                          : Icons.shield_rounded,
                      size: 12,
                      color: widget.allowSelection
                          ? ShishoraColors.orangeBright
                          : ShishoraColors.foundChildTeal,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.allowSelection
                          ? 'Tap anywhere to pin exact spot'
                          : 'Approximate safety zone displayed',
                      style: const TextStyle(
                        color: ShishoraColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShishoraColors.navyBackground.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ShishoraColors.purpleBorder),
            ),
            child: Icon(icon, size: 18, color: ShishoraColors.white),
          ),
        ),
      ),
    );
  }
}

class _FallbackMapPainter extends CustomPainter {
  const _FallbackMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0F172A),
          Color(0xFF1A1438),
          Color(0xFF11182D),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFF332863).withValues(alpha: 0.45)
      ..strokeWidth = 1;
    const step = 34.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle stylized arterial road lines
    final roadPaint = Paint()
      ..color = const Color(0xFF473784).withValues(alpha: 0.55)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke;
    final path1 = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.42,
        size.width,
        size.height * 0.25,
      );
    final path2 = Path()
      ..moveTo(size.width * 0.18, 0)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.55,
        size.width * 0.85,
        size.height,
      );
    canvas.drawPath(path1, roadPaint);
    canvas.drawPath(path2, roadPaint);

    // Subtle concentric safety radar rings
    final ringPaint = Paint()
      ..color = ShishoraColors.orange.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 44, ringPaint);
    canvas.drawCircle(center, 82, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
