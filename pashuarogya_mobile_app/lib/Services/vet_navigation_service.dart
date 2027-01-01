import 'dart:convert';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Model/vet/farmer_location_model.dart';

enum VetTravelMode {
  vetVan,
  twoWheeler,
}

class DoctorOrigin {
  const DoctorOrigin({
    required this.coordinates,
    required this.label,
    required this.isLiveGps,
  });

  final LatLng coordinates;
  final String label;
  final bool isLiveGps;
}

class RouteDirectionStep {
  const RouteDirectionStep({
    required this.instruction,
    required this.roadName,
    required this.distanceText,
    required this.durationText,
    required this.maneuverType,
    required this.location,
  });

  final String instruction;
  final String roadName;
  final String distanceText;
  final String durationText;
  final String maneuverType;
  final LatLng location;
}

class VetRoutePlan {
  const VetRoutePlan({
    required this.origin,
    required this.originLabel,
    required this.destination,
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMinutes,
    required this.steps,
    required this.isLiveOsrmRoute,
    required this.travelMode,
  });

  final LatLng origin;
  final String originLabel;
  final LatLng destination;
  final List<LatLng> polylinePoints;
  final double distanceKm;
  final int durationMinutes;
  final List<RouteDirectionStep> steps;
  final bool isLiveOsrmRoute;
  final VetTravelMode travelMode;

  String get formattedDistance =>
      distanceKm < 1.0 ? '${(distanceKm * 1000).round()} m' : '${distanceKm.toStringAsFixed(1)} km';

  String get formattedDuration {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    }
    final hrs = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    return mins == 0 ? '${hrs}h' : '${hrs}h ${mins}m';
  }
}

/// Handles doctor GPS detection, real road-following directions via OSRM
/// (with reliable offline rural fallback), and launching external Maps/Phone apps.
class VetNavigationService {
  VetNavigationService._();
  static final VetNavigationService instance = VetNavigationService._();

  /// Resolves the doctor's starting point.
  /// If live GPS is available and within regional range (<= 300 km of the farmer),
  /// uses live GPS; otherwise cleanly falls back to the clinic base location.
  Future<DoctorOrigin> resolveDoctorOrigin({
    required FarmerLocation farmer,
    bool requestPermission = false,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _clinicOrigin();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 4),
          ),
        );
        final gpsPoint = LatLng(pos.latitude, pos.longitude);
        final distKm = haversineKm(gpsPoint, farmer.coordinates);

        // Guard against default emulator GPS coordinates overseas (e.g. California)
        if (distKm <= 300.0) {
          return DoctorOrigin(
            coordinates: gpsPoint,
            label: 'Your Live GPS Location',
            isLiveGps: true,
          );
        }
      }
    } catch (_) {
      // Fall back safely to clinic base in offline/emulator/test environments.
    }
    return _clinicOrigin();
  }

  DoctorOrigin _clinicOrigin() {
    return const DoctorOrigin(
      coordinates: FarmerLocationDirectory.clinicLocation,
      label: FarmerLocationDirectory.clinicName,
      isLiveGps: false,
    );
  }

  /// Fetches real road-following directions from OSRM, falling back gracefully
  /// to a computed multi-waypoint rural route when offline or in test mode.
  Future<VetRoutePlan> fetchDirections({
    required LatLng origin,
    required String originLabel,
    required FarmerLocation farmer,
    required VetTravelMode mode,
    bool allowNetwork = true,
  }) async {
    if (allowNetwork) {
      try {
        final uri = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/'
          '${origin.longitude},${origin.latitude};'
          '${farmer.longitude},${farmer.latitude}'
          '?overview=full&geometries=geojson&steps=true',
        );
        final response = await http.get(
          uri,
          headers: const {'User-Agent': 'PashuArogyaVetApp/1.0'},
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final parsed = _parseOsrmResponse(
            body: response.body,
            origin: origin,
            originLabel: originLabel,
            farmer: farmer,
            mode: mode,
          );
          if (parsed != null) return parsed;
        }
      } catch (_) {
        // Offline or network timeout: seamlessly use computed fallback route below.
      }
    }

    return buildOfflineFallbackRoute(
      origin: origin,
      originLabel: originLabel,
      farmer: farmer,
      mode: mode,
    );
  }

  VetRoutePlan? _parseOsrmResponse({
    required String body,
    required LatLng origin,
    required String originLabel,
    required FarmerLocation farmer,
    required VetTravelMode mode,
  }) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    final routes = decoded['routes'];
    if (routes is! List || routes.isEmpty) return null;

    final primary = routes.first as Map<String, dynamic>;
    final geometry = primary['geometry'] as Map<String, dynamic>?;
    final coords = geometry?['coordinates'] as List?;
    if (coords == null || coords.length < 2) return null;

    final points = <LatLng>[];
    for (final c in coords) {
      if (c is List && c.length >= 2) {
        points.add(LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()));
      }
    }

    final distMeters = (primary['distance'] as num?)?.toDouble() ?? 0.0;
    final durationSecs = (primary['duration'] as num?)?.toDouble() ?? 0.0;
    final distanceKm = math.max(0.2, distMeters / 1000.0);

    // Rural two-wheelers navigate village lanes slightly faster than a vet van
    final modeFactor = mode == VetTravelMode.twoWheeler ? 0.85 : 1.05;
    final durationMins = math.max(2, ((durationSecs / 60.0) * modeFactor).round());

    final parsedSteps = <RouteDirectionStep>[];
    final legs = primary['legs'] as List?;
    if (legs != null && legs.isNotEmpty) {
      final rawSteps = (legs.first as Map<String, dynamic>)['steps'] as List?;
      if (rawSteps != null) {
        for (final raw in rawSteps) {
          if (raw is! Map<String, dynamic>) continue;
          final maneuver = raw['maneuver'] as Map<String, dynamic>? ?? {};
          final type = maneuver['type']?.toString() ?? 'continue';
          final modifier = maneuver['modifier']?.toString() ?? '';
          final roadName = (raw['name']?.toString() ?? '').trim();
          final stepDist = (raw['distance'] as num?)?.toDouble() ?? 0.0;
          final stepDur = (raw['duration'] as num?)?.toDouble() ?? 0.0;
          final locList = maneuver['location'] as List?;
          final stepLoc = (locList != null && locList.length >= 2)
              ? LatLng((locList[1] as num).toDouble(), (locList[0] as num).toDouble())
              : farmer.coordinates;

          parsedSteps.add(
            RouteDirectionStep(
              instruction: _formatOsrmInstruction(
                type: type,
                modifier: modifier,
                roadName: roadName,
                farmer: farmer,
              ),
              roadName: roadName.isEmpty ? farmer.approachRoad : roadName,
              distanceText: _formatMeters(stepDist),
              durationText: '${math.max(1, ((stepDur / 60.0) * modeFactor).round())} min',
              maneuverType: _normalizeManeuver(type, modifier),
              location: stepLoc,
            ),
          );
        }
      }
    }

    return VetRoutePlan(
      origin: origin,
      originLabel: originLabel,
      destination: farmer.coordinates,
      polylinePoints: points,
      distanceKm: distanceKm,
      durationMinutes: durationMins,
      steps: parsedSteps.isNotEmpty
          ? parsedSteps
          : _buildFallbackSteps(origin, farmer, distanceKm, durationMins),
      isLiveOsrmRoute: true,
      travelMode: mode,
    );
  }

  /// Generates a realistic curved road path and rural turn-by-turn directions
  /// when offline or in test environments.
  VetRoutePlan buildOfflineFallbackRoute({
    required LatLng origin,
    required String originLabel,
    required FarmerLocation farmer,
    required VetTravelMode mode,
  }) {
    final dest = farmer.coordinates;
    final straightKm = haversineKm(origin, dest);
    final roadKm = math.max(0.8, straightKm * 1.24);
    final avgSpeedKmh = mode == VetTravelMode.twoWheeler ? 36.0 : 30.0;
    final durationMins = math.max(4, ((roadKm / avgSpeedKmh) * 60).round());

    final points = _generateCurvedPath(origin, dest, segments: 18);
    final steps = _buildFallbackSteps(origin, farmer, roadKm, durationMins);

    return VetRoutePlan(
      origin: origin,
      originLabel: originLabel,
      destination: dest,
      polylinePoints: points,
      distanceKm: roadKm,
      durationMinutes: durationMins,
      steps: steps,
      isLiveOsrmRoute: false,
      travelMode: mode,
    );
  }

  List<LatLng> _generateCurvedPath(LatLng start, LatLng end, {int segments = 16}) {
    final dLat = end.latitude - start.latitude;
    final dLng = end.longitude - start.longitude;
    // Slight perpendicular offset to create a realistic curved road profile
    final ctrlLat = (start.latitude + end.latitude) / 2 + dLng * 0.14;
    final ctrlLng = (start.longitude + end.longitude) / 2 - dLat * 0.14;

    final pts = <LatLng>[];
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final inv = 1 - t;
      final lat = inv * inv * start.latitude + 2 * inv * t * ctrlLat + t * t * end.latitude;
      final lng = inv * inv * start.longitude + 2 * inv * t * ctrlLng + t * t * end.longitude;
      pts.add(LatLng(lat, lng));
    }
    return pts;
  }

  List<RouteDirectionStep> _buildFallbackSteps(
    LatLng origin,
    FarmerLocation farmer,
    double totalKm,
    int totalMins,
  ) {
    final bearing = _cardinalDirection(origin, farmer.coordinates);
    final seg1Km = totalKm * 0.20;
    final seg2Km = totalKm * 0.52;
    final seg3Km = totalKm * 0.22;
    final seg4Km = math.max(0.15, totalKm * 0.06);

    final mid1 = _lerpLatLng(origin, farmer.coordinates, 0.25);
    final mid2 = _lerpLatLng(origin, farmer.coordinates, 0.72);
    final nearDest = _lerpLatLng(origin, farmer.coordinates, 0.92);

    return [
      RouteDirectionStep(
        instruction: 'Head $bearing from clinic towards ${farmer.approachRoad}',
        roadName: farmer.approachRoad,
        distanceText: _formatMeters(seg1Km * 1000),
        durationText: '${math.max(1, (totalMins * 0.2).round())} min',
        maneuverType: 'depart',
        location: origin,
      ),
      RouteDirectionStep(
        instruction: 'Continue straight along ${farmer.approachRoad}',
        roadName: farmer.approachRoad,
        distanceText: _formatMeters(seg2Km * 1000),
        durationText: '${math.max(1, (totalMins * 0.5).round())} min',
        maneuverType: 'straight',
        location: mid1,
      ),
      RouteDirectionStep(
        instruction: 'Turn towards ${farmer.village.split('(').first.trim()} approach lane',
        roadName: farmer.landmark,
        distanceText: _formatMeters(seg3Km * 1000),
        durationText: '${math.max(1, (totalMins * 0.22).round())} min',
        maneuverType: 'turn-right',
        location: mid2,
      ),
      RouteDirectionStep(
        instruction: 'Proceed past ${farmer.landmark}',
        roadName: farmer.fullAddress,
        distanceText: _formatMeters(seg4Km * 1000),
        durationText: '1 min',
        maneuverType: 'turn-left',
        location: nearDest,
      ),
      RouteDirectionStep(
        instruction: 'Arrive at ${farmer.farmerName}\'s Farm (${farmer.animalSummary})',
        roadName: farmer.fullAddress,
        distanceText: '0 m',
        durationText: 'Arrived',
        maneuverType: 'arrive',
        location: farmer.coordinates,
      ),
    ];
  }

  String _formatOsrmInstruction({
    required String type,
    required String modifier,
    required String roadName,
    required FarmerLocation farmer,
  }) {
    final targetRoad = roadName.isEmpty ? 'local village road' : roadName;
    switch (type) {
      case 'depart':
        return 'Head ${modifier.isEmpty ? 'out' : modifier} on $targetRoad';
      case 'arrive':
        return 'Arrive at ${farmer.farmerName}\'s Farm (${farmer.landmark})';
      case 'roundabout':
      case 'rotary':
        return 'Take exit at roundabout onto $targetRoad';
      case 'turn':
      case 'end of road':
      case 'fork':
        final dir = modifier.isEmpty ? 'ahead' : modifier;
        return 'Turn $dir onto $targetRoad';
      case 'merge':
        return 'Merge onto $targetRoad';
      default:
        return 'Continue on $targetRoad';
    }
  }

  String _normalizeManeuver(String type, String modifier) {
    if (type == 'depart') return 'depart';
    if (type == 'arrive') return 'arrive';
    if (type == 'roundabout' || type == 'rotary') return 'roundabout';
    if (modifier.contains('left')) return 'turn-left';
    if (modifier.contains('right')) return 'turn-right';
    return 'straight';
  }

  String _formatMeters(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  LatLng _lerpLatLng(LatLng a, LatLng b, double t) {
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );
  }

  String _cardinalDirection(LatLng from, LatLng to) {
    final dLat = to.latitude - from.latitude;
    final dLng = to.longitude - from.longitude;
    final ns = dLat >= 0 ? 'north' : 'south';
    final ew = dLng >= 0 ? 'east' : 'west';
    if (dLat.abs() > dLng.abs() * 2) return ns;
    if (dLng.abs() > dLat.abs() * 2) return ew;
    return '$ns-$ew';
  }

  /// Great-circle Haversine distance in kilometers.
  double haversineKm(LatLng a, LatLng b) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(b.latitude - a.latitude);
    final dLng = _degToRad(b.longitude - a.longitude);
    final sinLat = math.sin(dLat / 2);
    final sinLng = math.sin(dLng / 2);
    final h = sinLat * sinLat +
        math.cos(_degToRad(a.latitude)) *
            math.cos(_degToRad(b.latitude)) *
            sinLng *
            sinLng;
    return earthRadiusKm * 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
  }

  double _degToRad(double deg) => deg * (math.pi / 180.0);

  /// Launches Google Maps turn-by-turn GPS navigation externally.
  Future<bool> launchExternalMapsNavigation({
    required FarmerLocation farmer,
    LatLng? origin,
    VetTravelMode mode = VetTravelMode.vetVan,
  }) async {
    final travelModeParam = mode == VetTravelMode.twoWheeler ? 'two-wheeler' : 'driving';
    final queryParams = <String, String>{
      'api': '1',
      'destination': '${farmer.latitude},${farmer.longitude}',
      'travelmode': travelModeParam,
    };
    if (origin != null) {
      queryParams['origin'] = '${origin.latitude},${origin.longitude}';
    }

    final googleMapsUri = Uri.https('www.google.com', '/maps/dir/', queryParams);
    try {
      if (await canLaunchUrl(googleMapsUri)) {
        return await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    final geoUri = Uri.parse(
      'geo:${farmer.latitude},${farmer.longitude}'
      '?q=${farmer.latitude},${farmer.longitude}(${Uri.encodeComponent(farmer.farmerName)})',
    );
    try {
      if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}

    return false;
  }

  /// Opens the phone dialer for the farmer's contact number.
  Future<bool> callFarmer(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final telUri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (await canLaunchUrl(telUri)) {
        return await launchUrl(telUri);
      }
    } catch (_) {}
    return false;
  }

  /// Builds a shareable Google Maps URL for the farmer's farm location.
  String googleMapsShareUrl(FarmerLocation farmer) {
    return 'https://www.google.com/maps/search/?api=1&query=${farmer.latitude},${farmer.longitude}';
  }
}

