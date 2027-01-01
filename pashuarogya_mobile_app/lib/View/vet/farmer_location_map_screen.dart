import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Services/vet_navigation_service.dart';

/// Interactive map & turn-by-turn directions screen allowing veterinary doctors
/// to locate a farmer's farm, inspect the road route from their clinic/GPS,
/// view step-by-step rural directions, call the farmer, or launch Google Maps.
class FarmerLocationMapScreen extends StatefulWidget {
  const FarmerLocationMapScreen({
    required this.location,
    this.nearbyLocations = const [],
    this.enableLiveNetwork = true,
    super.key,
  });

  final FarmerLocation location;
  final List<FarmerLocation> nearbyLocations;
  final bool enableLiveNetwork;

  @override
  State<FarmerLocationMapScreen> createState() => _FarmerLocationMapScreenState();
}

class _FarmerLocationMapScreenState extends State<FarmerLocationMapScreen> {
  final MapController _mapController = MapController();
  late final http.Client _tileHttpClient;
  late final NetworkTileProvider _tileProvider;

  late FarmerLocation _activeLocation;
  DoctorOrigin _origin = const DoctorOrigin(
    coordinates: FarmerLocationDirectory.clinicLocation,
    label: FarmerLocationDirectory.clinicName,
    isLiveGps: false,
  );
  VetTravelMode _travelMode = VetTravelMode.vetVan;
  VetRoutePlan? _routePlan;
  bool _isLoadingRoute = false;
  bool _isLocatingGps = false;
  bool _isMapExpanded = false;
  bool _mapReady = false;
  int? _selectedStepIndex;

  @override
  void initState() {
    super.initState();
    _activeLocation = widget.location;
    _tileHttpClient = http.Client();
    _tileProvider = NetworkTileProvider(
      httpClient: _tileHttpClient,
      silenceExceptions: true,
      cachingProvider: const DisabledMapCachingProvider(),
    );

    // Populate immediate offline route so the map renders a path on frame 1
    _routePlan = VetNavigationService.instance.buildOfflineFallbackRoute(
      origin: _origin.coordinates,
      originLabel: _origin.label,
      farmer: _activeLocation,
      mode: _travelMode,
    );

    _initializeOriginAndRoute();
  }

  @override
  void dispose() {
    _tileProvider.dispose();
    _tileHttpClient.close();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initializeOriginAndRoute() async {
    if (!widget.enableLiveNetwork) return;
    final resolvedOrigin = await VetNavigationService.instance.resolveDoctorOrigin(
      farmer: _activeLocation,
      requestPermission: false,
    );
    if (!mounted) return;
    setState(() => _origin = resolvedOrigin);
    await _loadRoute(fitCamera: true);
  }

  Future<void> _loadRoute({bool fitCamera = false}) async {
    if (!mounted) return;
    setState(() => _isLoadingRoute = true);

    final plan = await VetNavigationService.instance.fetchDirections(
      origin: _origin.coordinates,
      originLabel: _origin.label,
      farmer: _activeLocation,
      mode: _travelMode,
      allowNetwork: widget.enableLiveNetwork,
    );

    if (!mounted) return;
    setState(() {
      _routePlan = plan;
      _isLoadingRoute = false;
      _selectedStepIndex = null;
    });

    if (fitCamera && _mapReady) {
      _fitRouteBounds();
    }
  }

  Future<void> _locateDoctorGps() async {
    setState(() => _isLocatingGps = true);
    final resolved = await VetNavigationService.instance.resolveDoctorOrigin(
      farmer: _activeLocation,
      requestPermission: true,
    );
    if (!mounted) return;
    setState(() {
      _origin = resolved;
      _isLocatingGps = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resolved.isLiveGps
              ? 'Updated starting point to your live GPS location.'
              : 'Using ${resolved.label} as route starting point.',
        ),
        backgroundColor: Brand.forest,
      ),
    );
    await _loadRoute(fitCamera: true);
  }

  void _fitRouteBounds() {
    if (!_mapReady) return;
    final points = _routePlan?.polylinePoints ??
        [_origin.coordinates, _activeLocation.coordinates];
    if (points.length < 2) {
      _mapController.move(_activeLocation.coordinates, 14);
      return;
    }
    try {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(48),
          maxZoom: 15.5,
        ),
      );
    } catch (_) {
      _mapController.move(_activeLocation.coordinates, 13.0);
    }
  }

  void _zoomBy(double delta) {
    if (!_mapReady) return;
    final cam = _mapController.camera;
    final nextZoom = (cam.zoom + delta).clamp(5.0, 18.0);
    _mapController.move(cam.center, nextZoom);
  }

  void _switchFarmerTarget(FarmerLocation nextLocation) {
    if (nextLocation.farmerName == _activeLocation.farmerName &&
        nextLocation.latitude == _activeLocation.latitude) {
      return;
    }
    setState(() {
      _activeLocation = nextLocation;
      _routePlan = VetNavigationService.instance.buildOfflineFallbackRoute(
        origin: _origin.coordinates,
        originLabel: _origin.label,
        farmer: _activeLocation,
        mode: _travelMode,
      );
    });
    _loadRoute(fitCamera: true);
  }

  Future<void> _startExternalNavigation() async {
    final launched = await VetNavigationService.instance.launchExternalMapsNavigation(
      farmer: _activeLocation,
      origin: _origin.coordinates,
      mode: _travelMode,
    );
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Navigation ready for ${_activeLocation.farmerName} (${_activeLocation.formattedCoordinates})',
          ),
          backgroundColor: Brand.forest,
        ),
      );
    }
  }

  Future<void> _callFarmer() async {
    final launched = await VetNavigationService.instance.callFarmer(_activeLocation.phone);
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Calling ${_activeLocation.farmerName} (${_activeLocation.phone})...'),
          backgroundColor: Brand.forest,
        ),
      );
    }
  }

  Future<void> _copyGpsCoordinates() async {
    final url = VetNavigationService.instance.googleMapsShareUrl(_activeLocation);
    final payload = '${_activeLocation.farmerName} • ${_activeLocation.fullAddress}\n'
        'GPS: ${_activeLocation.formattedCoordinates}\n$url';
    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Farm address & GPS link copied to clipboard.'),
        backgroundColor: Brand.forest,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final plan = _routePlan!;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        leading: BackButton(
          color: isDark ? Colors.white : Brand.forest,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Route to ${_activeLocation.farmerName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            Text(
              _activeLocation.village,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Copy GPS Link',
            icon: Icon(
              Icons.copy_rounded,
              size: 20,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onPressed: _copyGpsCoordinates,
          ),
          IconButton(
            tooltip: 'Use My Live GPS',
            icon: _isLocatingGps
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  )
                : Icon(
                    Icons.my_location_rounded,
                    size: 21,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
            onPressed: _isLocatingGps ? null : _locateDoctorGps,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Interactive OpenStreetMap & Route Overlay
          Expanded(
            flex: _isMapExpanded ? 7 : 5,
            child: _buildMapViewport(context, plan, isDark),
          ),

          // 2. Farmer Location Details, Travel Mode & Turn-by-Turn Directions
          Expanded(
            flex: _isMapExpanded ? 3 : 6,
            child: _buildDirectionsPanel(context, plan, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildMapViewport(BuildContext context, VetRoutePlan plan, bool isDark) {
    final routeColor = _activeLocation.accentColor == Colors.redAccent
        ? const Color(0xFFE11D48)
        : const Color(0xFF16A34A);

    final otherPins = widget.nearbyLocations.where((loc) {
      return loc.farmerName != _activeLocation.farmerName ||
          loc.latitude != _activeLocation.latitude;
    }).toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? Brand.darkBorder : Brand.border,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCameraFit: CameraFit.coordinates(
                coordinates: plan.polylinePoints.length >= 2
                    ? plan.polylinePoints
                    : [_origin.coordinates, _activeLocation.coordinates],
                padding: const EdgeInsets.all(48),
                maxZoom: 15.0,
              ),
              minZoom: 5.0,
              maxZoom: 18.0,
              backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFE8F1EC),
              onMapReady: () {
                _mapReady = true;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.pashuarogya_mobile_app',
                tileProvider: _tileProvider,
                tileBuilder: isDark ? _darkModeTileBuilder : null,
              ),

              // Highlighted Route Polyline
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: plan.polylinePoints,
                    color: routeColor,
                    strokeWidth: 5.0,
                    borderColor: isDark ? const Color(0xFF0B1120) : Colors.white,
                    borderStrokeWidth: 2.5,
                  ),
                ],
              ),

              // Markers: Doctor Origin, Nearby Scheduled Farms, Target Farmer Farm
              MarkerLayer(
                markers: [
                  // Secondary nearby farm pins (when browsing scheduled visits)
                  ...otherPins.map(
                    (loc) => Marker(
                      point: loc.coordinates,
                      width: 96,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => _switchFarmerTarget(loc),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark ? Brand.darkSurface : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: loc.accentColor, width: 1.2),
                              ),
                              child: Text(
                                loc.farmerName.split(' ').first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                            ),
                            Icon(Icons.location_pin, color: loc.accentColor, size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Doctor Starting Point Marker
                  Marker(
                    point: _origin.coordinates,
                    width: 118,
                    height: 54,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D4ED8),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Text(
                            _origin.isLiveGps ? 'You (Live GPS)' : 'Vet Clinic',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Farmer Destination Marker
                  Marker(
                    point: _activeLocation.coordinates,
                    width: 148,
                    height: 62,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: routeColor,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Text(
                            '${_activeLocation.farmerName} (Farm)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.location_on_rounded,
                          color: routeColor,
                          size: 32,
                          shadows: const [
                            Shadow(color: Colors.black45, blurRadius: 4),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top-left Live Route Badge
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: (isDark ? Brand.darkSurface : Colors.white).withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: plan.isLiveOsrmRoute ? const Color(0xFF22C55E) : Brand.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${plan.formattedDuration} • ${plan.formattedDistance}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  if (_isLoadingRoute) ...[
                    const SizedBox(width: 6),
                    const SizedBox(
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Right-side Map Controls (Zoom +, Zoom -, Fit Route, Expand Map)
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              children: [
                _mapControlBtn(
                  icon: Icons.add_rounded,
                  tooltip: 'Zoom In',
                  isDark: isDark,
                  onTap: () => _zoomBy(1.2),
                ),
                const SizedBox(height: 6),
                _mapControlBtn(
                  icon: Icons.remove_rounded,
                  tooltip: 'Zoom Out',
                  isDark: isDark,
                  onTap: () => _zoomBy(-1.2),
                ),
                const SizedBox(height: 6),
                _mapControlBtn(
                  icon: Icons.center_focus_strong_rounded,
                  tooltip: 'Fit Full Route',
                  isDark: isDark,
                  onTap: _fitRouteBounds,
                ),
                const SizedBox(height: 6),
                _mapControlBtn(
                  icon: _isMapExpanded
                      ? Icons.close_fullscreen_rounded
                      : Icons.open_in_full_rounded,
                  tooltip: _isMapExpanded ? 'Show More Directions' : 'Expand Map',
                  isDark: isDark,
                  onTap: () => setState(() => _isMapExpanded = !_isMapExpanded),
                ),
              ],
            ),
          ),

          // Bottom-left OpenStreetMap attribution pill
          Positioned(
            bottom: 8,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                plan.isLiveOsrmRoute
                    ? '© OpenStreetMap • OSRM Live Route'
                    : '© OpenStreetMap • Rural Route Guide',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Brand.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _darkModeTileBuilder(BuildContext context, Widget tileWidget, TileImage tile) {
    // Applies a clean night-map tone filter while keeping roads & rural labels crisp
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -0.82, 0, 0, 0, 215,
        0, -0.82, 0, 0, 222,
        0, 0, -0.78, 0, 230,
        0, 0, 0, 1, 0,
      ]),
      child: tileWidget,
    );
  }

  Widget _mapControlBtn({
    required IconData icon,
    required String tooltip,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: (isDark ? Brand.darkSurface : Colors.white).withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(11),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 19,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDirectionsPanel(BuildContext context, VetRoutePlan plan, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Drag handle accent
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Nearby Scheduled Visits Switcher (if multiple locations provided from Schedule)
          if (widget.nearbyLocations.length > 1) ...[
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.nearbyLocations.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final loc = widget.nearbyLocations[i];
                  final isCurrent = loc.farmerName == _activeLocation.farmerName &&
                      loc.latitude == _activeLocation.latitude;
                  return ChoiceChip(
                    label: Text(
                      loc.scheduleTime != null
                          ? '${loc.scheduleTime} • ${loc.farmerName.split(' ').first}'
                          : loc.farmerName,
                    ),
                    selected: isCurrent,
                    onSelected: (_) => _switchFarmerTarget(loc),
                    selectedColor: isDark ? Brand.darkPale : Brand.forest,
                    backgroundColor: isDark ? Brand.darkCard : Brand.cream,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    labelStyle: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isCurrent
                          ? (isDark ? const Color(0xFF86EFAC) : Colors.white)
                          : (isDark ? Brand.darkText : Brand.ink),
                    ),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Farmer Address & Animal Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: _activeLocation.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: _activeLocation.accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _activeLocation.farmerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                              ),
                              if (_activeLocation.urgencyLabel != null ||
                                  _activeLocation.visitType != null) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _activeLocation.accentColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Text(
                                      _activeLocation.visitType ?? _activeLocation.urgencyLabel!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: _activeLocation.accentColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _activeLocation.animalSummary,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _activeLocation.fullAddress,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Brand.darkText : Brand.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.signpost_rounded,
                      size: 14,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Landmark: ${_activeLocation.landmark}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.gps_fixed_rounded,
                      size: 13,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'GPS: ${_activeLocation.formattedCoordinates}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Travel Mode Selector & ETA Summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _travelModeChip(
                        mode: VetTravelMode.vetVan,
                        icon: Icons.directions_car_filled_rounded,
                        label: 'Vet Van / Car',
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _travelModeChip(
                        mode: VetTravelMode.twoWheeler,
                        icon: Icons.two_wheeler_rounded,
                        label: 'Two-Wheeler',
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Arrival',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${plan.formattedDuration} (${plan.formattedDistance})',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          Text(
                            'From: ${plan.originLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Action Buttons: Start Google Maps Navigation & Call Farmer
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _startExternalNavigation,
                  icon: const Icon(Icons.navigation_rounded, size: 17),
                  label: const Text(
                    'Start Navigation',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _activeLocation.accentColor == Colors.redAccent
                        ? const Color(0xFFE11D48)
                        : Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _callFarmer,
                  icon: const Icon(Icons.phone_rounded, size: 16, color: Brand.green),
                  label: const Text(
                    'Call Farmer',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : Brand.forest,
                    side: BorderSide(
                      color: isDark ? Brand.darkBorder : Brand.green,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Step-by-step Turn-by-Turn Directions Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Directions to Reach Farm',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              Text(
                '${plan.steps.length} steps',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ...plan.steps.asMap().entries.map((entry) {
            final idx = entry.key;
            final step = entry.value;
            final isSelected = _selectedStepIndex == idx;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: isSelected
                    ? (isDark ? Brand.darkPale : Brand.pale)
                    : (isDark ? Brand.darkCard : Brand.cream),
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedStepIndex = idx);
                    if (_mapReady) {
                      _mapController.move(step.location, 15.2);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: step.maneuverType == 'arrive'
                                ? Brand.green.withValues(alpha: 0.16)
                                : (isDark ? Brand.darkSurface : Colors.white),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                          ),
                          child: Icon(
                            _maneuverIcon(step.maneuverType),
                            size: 18,
                            color: step.maneuverType == 'arrive'
                                ? Brand.green
                                : (isDark ? const Color(0xFF86EFAC) : Brand.forest),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.instruction,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Brand.ink,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                step.roadName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Brand.darkMuted : Brand.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              step.distanceText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                              ),
                            ),
                            Text(
                              step.durationText,
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      ),
    );
  }

  Widget _travelModeChip({
    required VetTravelMode mode,
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final selected = _travelMode == mode;
    return GestureDetector(
      onTap: () {
        if (_travelMode == mode) return;
        setState(() => _travelMode = mode);
        _loadRoute();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? Brand.darkPale : Brand.forest)
              : (isDark ? Brand.darkSurface : Brand.cream),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                : (isDark ? Brand.darkBorder : Brand.border),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? (isDark ? const Color(0xFF86EFAC) : Colors.white)
                  : (isDark ? Brand.darkMuted : Brand.muted),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? (isDark ? const Color(0xFF86EFAC) : Colors.white)
                      : (isDark ? Brand.darkText : Brand.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _maneuverIcon(String maneuverType) {
    switch (maneuverType) {
      case 'depart':
        return Icons.my_location_rounded;
      case 'turn-left':
        return Icons.turn_left_rounded;
      case 'turn-right':
        return Icons.turn_right_rounded;
      case 'roundabout':
        return Icons.roundabout_right_rounded;
      case 'arrive':
        return Icons.flag_rounded;
      default:
        return Icons.straight_rounded;
    }
  }
}

