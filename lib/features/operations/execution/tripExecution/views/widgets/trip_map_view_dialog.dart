import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:transportation/core/constants/map_constants.dart';
import '../../models/trip_execution_detail_model.dart';

/// Representation of a route stop point on the map
class TripMapStopPoint {
  final int sequence;
  final int? waypointIndex;
  final String label;
  final LatLng latLng;
  final bool isStart;
  final bool isDestination;
  final TripRouteSegmentItem? segment;

  TripMapStopPoint({
    required this.sequence,
    this.waypointIndex,
    required this.label,
    required this.latLng,
    this.isStart = false,
    this.isDestination = false,
    this.segment,
  });
}

/// Full-screen dialog displaying interactive route map with Ola Maps directions
class TripMapViewDialog extends StatefulWidget {
  final String? tripNumber;
  final List<TripRouteSegmentItem> segments;
  final Map<String, dynamic>? vehicle;

  const TripMapViewDialog({
    super.key,
    this.tripNumber,
    required this.segments,
    this.vehicle,
  });

  @override
  State<TripMapViewDialog> createState() => _TripMapViewDialogState();
}

class _TripMapViewDialogState extends State<TripMapViewDialog> {
  final MapController _mapController = MapController();
  bool _isLoading = true;
  String? _errorMessage;
  List<TripMapStopPoint> _stopPoints = [];
  List<LatLng> _routeCoordinates = [];
  TripMapStopPoint? _selectedPoint;
  String? _routeSummaryDistance;
  String? _routeSummaryDuration;

  // Vehicle live location data
  LatLng? _vehicleLatLng;
  String? _vehicleNumber;
  String? _vehicleLocation;
  bool _showVehicleSelected = false;

  @override
  void initState() {
    super.initState();
    _prepareStopPoints();
    _prepareVehicleData();
    _fetchRoute();
  }

  /// Parses current vehicle GPS location from API response
  void _prepareVehicleData() {
    final v = widget.vehicle;
    if (v == null) return;

    _vehicleNumber = v['vehicleNumber']?.toString();
    _vehicleLocation = (v['gpsLastLocation']?.toString() ?? v['address']?.toString() ?? '')
        .replaceAll('_', ' ')
        .trim();

    // 1. Check currentGPSStatus list
    if (v['currentGPSStatus'] is List && (v['currentGPSStatus'] as List).isNotEmpty) {
      final first = (v['currentGPSStatus'] as List).first;
      if (first is Map) {
        final lat = double.tryParse(first['lat']?.toString() ?? '');
        final lng = double.tryParse(first['lng']?.toString() ?? '') ??
            double.tryParse(first['long']?.toString() ?? '');
        if (lat != null && lng != null && lat != 0 && lng != 0) {
          _vehicleLatLng = LatLng(lat, lng);
          return;
        }
      }
    }

    // 2. Direct lat / lng / long
    final lat = double.tryParse(v['lat']?.toString() ?? '');
    final lng = double.tryParse(v['lng']?.toString() ?? '') ??
        double.tryParse(v['long']?.toString() ?? '');
    if (lat != null && lng != null && lat != 0 && lng != 0) {
      _vehicleLatLng = LatLng(lat, lng);
    }
  }

  /// Extracts coordinates from segments with fallback to user's sample route coordinates
  void _prepareStopPoints() {
    final List<TripMapStopPoint> points = [];

    // Default sample coordinates provided in specification
    const sampleOrigin = LatLng(28.6304203, 77.21772159999999);
    const sampleWaypoint = LatLng(28.4594965, 77.0266383);
    const sampleDestination = LatLng(28.7040592, 77.10249019999999);

    if (widget.segments.isEmpty) {
      points.add(TripMapStopPoint(
        sequence: 1,
        label: 'Origin',
        latLng: sampleOrigin,
        isStart: true,
      ));
      points.add(TripMapStopPoint(
        sequence: 2,
        waypointIndex: 1,
        label: 'Waypoint',
        latLng: sampleWaypoint,
      ));
      points.add(TripMapStopPoint(
        sequence: 3,
        label: 'Destination',
        latLng: sampleDestination,
        isDestination: true,
      ));
    } else {
      final total = widget.segments.length;
      int waypointCount = 0;
      for (int i = 0; i < total; i++) {
        final seg = widget.segments[i];
        final isStart = i == 0;
        final isDestination = i == total - 1 && total > 1;
        final int? waypointIndex = (!isStart && !isDestination) ? ++waypointCount : null;

        LatLng? latLng = _extractSegmentLatLng(seg, isDestination: isDestination);

        // Fallback to sample coordinates if lat/lng are missing in segment data
        if (latLng == null) {
          if (isStart) {
            latLng = sampleOrigin;
          } else if (isDestination) {
            latLng = sampleDestination;
          } else {
            latLng = sampleWaypoint;
          }
        }

        points.add(TripMapStopPoint(
          sequence: seg.sequence > 0 ? seg.sequence : (i + 1),
          waypointIndex: waypointIndex,
          label: seg.location.isNotEmpty ? seg.location : 'Stop ${i + 1}',
          latLng: latLng,
          isStart: isStart,
          isDestination: isDestination,
          segment: seg,
        ));
      }
    }

    _stopPoints = points;
    if (_stopPoints.isNotEmpty) {
      _selectedPoint = _stopPoints.first;
    }
  }

  LatLng? _extractSegmentLatLng(TripRouteSegmentItem seg, {bool isDestination = false}) {
    double? parse(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    bool isValid(double? lat, double? lng) {
      if (lat == null || lng == null) return false;
      if (lat == 0.0 && lng == 0.0) return false;
      return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
    }

    // 1. Check rawJson fields
    final raw = seg.rawJson;
    double? lat = parse(raw['lat'] ?? raw['latitude'] ?? raw['coordinates']?['lat'] ?? raw['geoPoint']?['lat']);
    double? lng = parse(raw['lng'] ?? raw['longitude'] ?? raw['coordinates']?['lng'] ?? raw['geoPoint']?['lng']);
    if (isValid(lat, lng)) return LatLng(lat!, lng!);

    // 2. Check fromLocation / toLocation
    final targetLoc = isDestination
        ? (seg.toLocation ?? seg.fromLocation)
        : (seg.fromLocation ?? seg.toLocation);

    if (targetLoc is Map) {
      lat = parse(targetLoc['lat'] ?? targetLoc['latitude'] ?? targetLoc['coordinates']?['lat'] ?? targetLoc['geoPoint']?['lat']);
      lng = parse(targetLoc['lng'] ?? targetLoc['longitude'] ?? targetLoc['coordinates']?['lng'] ?? targetLoc['geoPoint']?['lng']);
      if (isValid(lat, lng)) return LatLng(lat!, lng!);
    }

    return null;
  }

  /// Calls Ola Maps Directions API via POST
  Future<void> _fetchRoute() async {
    if (_stopPoints.length < 2) {
      setState(() {
        _isLoading = false;
        _routeCoordinates = _stopPoints.map((p) => p.latLng).toList();
      });
      _fitMapToBounds();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final origin = _stopPoints.first.latLng;
    final destination = _stopPoints.last.latLng;
    final waypoints = _stopPoints.sublist(1, _stopPoints.length - 1).map((p) => p.latLng).toList();

    final originParam = '${origin.latitude},${origin.longitude}';
    final destParam = '${destination.latitude},${destination.longitude}';
    final waypointsParam = waypoints.map((w) => '${w.latitude},${w.longitude}').join('|');

    final apiKeys = [MapConstants.olaMapsApiKey, ...MapConstants.fallbackApiKeys];
    bool requestSucceeded = false;

    for (final key in apiKeys) {
      try {
        final queryParameters = <String, String>{
          'api_key': key,
          'origin': originParam,
          'destination': destParam,
          if (waypointsParam.isNotEmpty) 'waypoints': waypointsParam,
          'alternatives': 'false',
          'steps': 'true',
          'overview': 'full',
          'language': 'en',
          'route_preference': 'fastest',
        };

        final uri = Uri.https('api.olamaps.io', '/routing/v1/directions/basic', queryParameters);

        final response = await http.post(
          uri,
          headers: {
            'Accept': 'application/json',
          },
        ).timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 'SUCCESS' && data['routes'] is List && (data['routes'] as List).isNotEmpty) {
            final route = data['routes'][0];
            final encodedPolyline = route['overview_polyline']?.toString() ?? '';

            if (encodedPolyline.isNotEmpty) {
              final decoded = _decodePolyline(encodedPolyline);
              if (decoded.isNotEmpty) {
                // Parse distance & duration from legs if present
                double totalDistanceMeters = 0;
                int totalDurationSeconds = 0;
                if (route['legs'] is List) {
                  for (final leg in route['legs']) {
                    totalDistanceMeters += (leg['distance'] as num?)?.toDouble() ?? 0.0;
                    totalDurationSeconds += (leg['duration'] as num?)?.toInt() ?? 0;
                  }
                }

                if (mounted) {
                  setState(() {
                    _routeCoordinates = decoded;
                    _isLoading = false;
                    if (totalDistanceMeters > 0) {
                      _routeSummaryDistance = '${(totalDistanceMeters / 1000).toStringAsFixed(1)} km';
                    }
                    if (totalDurationSeconds > 0) {
                      final mins = (totalDurationSeconds / 60).round();
                      final hrs = mins ~/ 60;
                      final remMins = mins % 60;
                      _routeSummaryDuration = hrs > 0 ? '${hrs}h ${remMins}m' : '${remMins}m';
                    }
                  });
                  requestSucceeded = true;
                  _fitMapToBounds();
                  break;
                }
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Ola Maps API attempt failed with key $key: $e');
      }
    }

    if (!requestSucceeded && mounted) {
      // Fallback straight lines between stop points
      setState(() {
        _isLoading = false;
        _routeCoordinates = _stopPoints.map((p) => p.latLng).toList();
        _errorMessage = 'Live route could not be loaded. Displaying direct path.';
      });
      _fitMapToBounds();
    }
  }

  /// Decodes Google/Ola Maps polyline string into List of LatLng
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && index < encoded.length);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        if (index >= encoded.length) break;
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && index < encoded.length);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      final pointLat = lat / 1e5;
      final pointLng = lng / 1e5;
      if (pointLat >= -90 && pointLat <= 90 && pointLng >= -180 && pointLng <= 180) {
        points.add(LatLng(pointLat, pointLng));
      }
    }
    return points;
  }

  void _fitMapToBounds() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pointsToFit = _routeCoordinates.isNotEmpty
          ? List<LatLng>.from(_routeCoordinates)
          : _stopPoints.map((p) => p.latLng).toList();

      if (_vehicleLatLng != null) {
        pointsToFit.add(_vehicleLatLng!);
      }

      if (pointsToFit.isEmpty) return;

      if (pointsToFit.length == 1) {
        _mapController.move(pointsToFit.first, 13.0);
        return;
      }

      final bounds = LatLngBounds.fromPoints(pointsToFit);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(40),
        ),
      );
    });
  }

  void _zoomIn() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, math.min(zoom + 1, 18.0));
  }

  void _zoomOut() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, math.max(zoom - 1, 3.0));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    final initialCenter = _stopPoints.isNotEmpty
        ? _stopPoints.first.latLng
        : const LatLng(28.6304203, 77.21772159999999);

    return Dialog.fullscreen(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
              // ─── Header matching Web "Map View - Points Progress" ───
              _buildHeader(isDark),

              // ─── Optional summary strip ──────────────────────────────
              if (_routeSummaryDistance != null || _routeSummaryDuration != null)
                _buildRouteSummaryStrip(isDark),

              // ─── Map View ───────────────────────────────────────────
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: initialCenter,
                        initialZoom: 11.0,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.jivonex.transportation',
                        ),
                        if (_routeCoordinates.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: _routeCoordinates,
                                strokeWidth: 4.5,
                                color: const Color(0xFF0EA5E9),
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            ..._stopPoints.map((point) {
                              return Marker(
                                point: point.latLng,
                                width: 32,
                                height: 32,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedPoint = point;
                                      _showVehicleSelected = false;
                                    });
                                  },
                                  child: _buildStopMarkerWidget(point),
                                ),
                              );
                            }),
                            if (_vehicleLatLng != null)
                              Marker(
                                point: _vehicleLatLng!,
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                child: _buildVehicleMarkerWidget(),
                              ),
                          ],
                        ),
                      ],
                    ),

                    // Zoom in / Zoom out Leaflet-style control buttons on top-left
                    Positioned(
                      top: 14,
                      left: 14,
                      child: _buildZoomControls(isDark),
                    ),

                    // Floating Live Vehicle Status Card (matching Web)
                    if (_vehicleNumber != null || _vehicleLocation != null)
                      _buildVehicleFloatingPill(isDark),

                    // Re-center floating button on top-right
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Material(
                        color: Colors.white,
                        elevation: 3,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _fitMapToBounds,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.my_location_rounded,
                              size: 18,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Selected stop info pill floating at bottom of map
                    if (_selectedPoint != null)
                      Positioned(
                        bottom: 12,
                        left: 14,
                        right: 14,
                        child: _buildSelectedPointCard(_selectedPoint!, isDark),
                      ),

                    // Selected vehicle info card floating at bottom if tapped
                    if (_showVehicleSelected)
                      Positioned(
                        bottom: 12,
                        left: 14,
                        right: 14,
                        child: _buildSelectedVehicleCard(isDark),
                      ),

                    // Loading Overlay
                    if (_isLoading)
                      Container(
                        color: Colors.white.withValues(alpha: 0.75),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0F172A) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.2),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Loading route from Ola Maps...',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Non-blocking warning banner if live route fallback was used
                    if (_errorMessage != null)
                      Positioned(
                        top: 10,
                        left: 60,
                        right: 60,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFFD97706)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF92400E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ─── Footer matching Web with yellow Close button ───────
              _buildFooter(isDark),
            ],
          ),
        ),
      );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Map View - Points Progress',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
                if (widget.tripNumber != null && widget.tripNumber!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.tripNumber!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Top right circular yellow close button matching web screenshot
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFF59E0B),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSummaryStrip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFFF8FAFC),
      child: Row(
        children: [
          const Icon(Icons.route_rounded, size: 15, color: Color(0xFF0284C7)),
          const SizedBox(width: 6),
          if (_routeSummaryDistance != null) ...[
            const Text(
              'Distance: ',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
            Text(
              _routeSummaryDistance!,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
          if (_routeSummaryDistance != null && _routeSummaryDuration != null)
            const Text('  •  ', style: TextStyle(color: Color(0xFF94A3B8))),
          if (_routeSummaryDuration != null) ...[
            const Text(
              'ETA: ',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
            Text(
              _routeSummaryDuration!,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
          const Spacer(),
          Text(
            '${_stopPoints.length} Stops',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomControls(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: _zoomIn,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              child: Icon(Icons.add, size: 18, color: Color(0xFF334155)),
            ),
          ),
          Container(
            height: 1,
            width: 26,
            color: const Color(0xFFE2E8F0),
          ),
          InkWell(
            onTap: _zoomOut,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              child: Icon(Icons.remove, size: 18, color: Color(0xFF334155)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopMarkerWidget(TripMapStopPoint point) {
    Color color;
    String symbol;

    if (point.isStart) {
      color = const Color(0xFF16A34A); // Green for Start
      symbol = 'S';
    } else if (point.isDestination) {
      color = const Color(0xFFDC2626); // Red for Destination
      symbol = 'D';
    } else {
      color = const Color(0xFF0EA5E9); // Sky blue for Waypoints
      symbol = '${point.waypointIndex ?? (point.sequence - 1 > 0 ? point.sequence - 1 : point.sequence)}';
    }

    final isSelected = _selectedPoint?.sequence == point.sequence;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isSelected ? 32 : 28,
      height: isSelected ? 32 : 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: isSelected ? 2.5 : 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          symbol,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPointCard(TripMapStopPoint point, bool isDark) {
    Color badgeColor;
    String typeLabel;
    if (point.isStart) {
      badgeColor = const Color(0xFF16A34A);
      typeLabel = 'Start (Origin)';
    } else if (point.isDestination) {
      badgeColor = const Color(0xFFDC2626);
      typeLabel = 'Destination';
    } else {
      badgeColor = const Color(0xFF0EA5E9);
      final num = point.waypointIndex ?? (point.sequence - 1 > 0 ? point.sequence - 1 : point.sequence);
      typeLabel = 'Stop $num';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              typeLabel,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: badgeColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              point.label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.close, size: 16, color: Color(0xFF94A3B8)),
            onPressed: () {
              setState(() {
                _selectedPoint = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Stops legend
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLegendDot(const Color(0xFF16A34A), 'Start (S)'),
              const SizedBox(width: 10),
              _buildLegendDot(const Color(0xFF0EA5E9), 'Waypoints'),
              const SizedBox(width: 10),
              _buildLegendDot(const Color(0xFFDC2626), 'Dest (D)'),
              if (_vehicleLatLng != null) ...[
                const SizedBox(width: 10),
                _buildLegendDot(const Color(0xFF2563EB), 'Vehicle'),
              ],
            ],
          ),
          // Yellow Close button matching web screenshot bottom right
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
            label: const Text(
              'Close',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  /// Vehicle live location marker matching web layout (circular icon + dark vehicle tag)
  Widget _buildVehicleMarkerWidget() {
    final vNum = _vehicleNumber ?? 'Vehicle';
    return GestureDetector(
      onTap: () {
        setState(() {
          _showVehicleSelected = true;
          _selectedPoint = null;
        });
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Circular Vehicle Icon with Halo (matches Web) - centered exactly at GPS coordinates
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          // Dark vehicle number badge (matches Web) attached to the right of icon
          Positioned(
            left: 36,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white24, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                vNum,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Floating live vehicle status card at top right (matches Web)
  Widget _buildVehicleFloatingPill(bool isDark) {
    if (_vehicleNumber == null && _vehicleLocation == null) return const SizedBox.shrink();
    return Positioned(
      top: 14,
      right: 56,
      child: GestureDetector(
        onTap: () {
          if (_vehicleLatLng != null) {
            _mapController.move(_vehicleLatLng!, 13.0);
            setState(() {
              _showVehicleSelected = true;
              _selectedPoint = null;
            });
          }
        },
        child: Container(
          constraints: const BoxConstraints(maxWidth: 200),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.local_shipping_rounded,
                size: 13,
                color: Color(0xFF2563EB),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _vehicleNumber ?? 'Vehicle',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_vehicleLocation != null && _vehicleLocation!.isNotEmpty)
                      Text(
                        _vehicleLocation!,
                        style: TextStyle(
                          fontSize: 9,
                          color: isDark ? Colors.white60 : const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bottom details card when vehicle pin is selected
  Widget _buildSelectedVehicleCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2563EB).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              size: 20,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LIVE GPS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _vehicleNumber ?? 'Vehicle',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                if (_vehicleLocation != null && _vehicleLocation!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    _vehicleLocation!,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: () {
              setState(() {
                _showVehicleSelected = false;
              });
            },
          ),
        ],
      ),
    );
  }
}
