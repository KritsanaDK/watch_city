import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../constants/colors.dart';
import '../providers/api_service.dart';
import '../screens/issue_report_screen.dart';

class GoogleMaps extends StatefulWidget {
  const GoogleMaps({
    super.key,
    required this.mode,
    this.onLocationSelected,
    this.categoryIds,
    this.typeIds,
    this.statuses,
  });

  final String mode; // new | view | info | staff
  final ValueChanged<LatLng>? onLocationSelected;
  final String? categoryIds;
  final String? typeIds;
  final String? statuses;

  @override
  State<GoogleMaps> createState() => _GoogleMapsState();
}

class _GoogleMapsState extends State<GoogleMaps> {
  GoogleMapController? _mapController;

  final Set<Marker> _markers = {};
  final Map<String, BitmapDescriptor> _iconCache = {};

  bool _isFetching = false;
  bool _isLocating = false;

  Timer? _debounce;
  MapType _mapType = MapType.normal;

  LatLng? _currentLatLng;

  double north = 18.9;
  double south = 18.7;
  double east = 99.1;
  double west = 98.8;

  // =====================================================
  // LOCATION
  // =====================================================

  Future<bool> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<Position?> _getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    if (!await _ensurePermission()) return null;

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  Future<void> _moveToCurrentLocation() async {
    if (!mounted) return;

    setState(() => _isLocating = true);

    final position = await _getCurrentPosition();
    if (!mounted) return;

    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      _currentLatLng = latLng;

      _addOrReplaceSelectedMarker(latLng);

      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 16),
      );
    }

    if (mounted) {
      setState(() => _isLocating = false);
    }
  }

  // =====================================================
  // MAP / MARKER
  // =====================================================

  void _toggleMapType() {
    setState(() {
      _mapType = _mapType == MapType.normal
          ? MapType.satellite
          : _mapType == MapType.satellite
          ? MapType.terrain
          : MapType.normal;
    });
  }

  void _addOrReplaceSelectedMarker(LatLng position) {
    final marker = Marker(
      markerId: const MarkerId('selected_location'),
      position: position,
      infoWindow: InfoWindow(
        title: 'Selected location',
        snippet: '${position.latitude}, ${position.longitude}',
      ),
      onTap: () async {
        if (!mounted || widget.mode != 'new') return;

        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                IssueReportScreen(currentLatLng: position, mode: 'new'),
          ),
        );

        if (!mounted) return;
        _getIncidentsMap();
      },
    );

    setState(() {
      _markers.removeWhere((m) => m.markerId.value == 'selected_location');
      _markers.add(marker);
    });
  }

  // =====================================================
  // ICON
  // =====================================================

  Future<BitmapDescriptor> getIncidentIcon(
    String iconName,
    Color iconColor, {
    Color backgroundColor = Colors.white,
  }) async {
    final path = 'assets/png/${iconName.toLowerCase()}.png';

    final ByteData data = await rootBundle.load(path);
    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 40,
    );
    final ui.FrameInfo fi = await codec.getNextFrame();

    const double padding = 6;
    final double size = fi.image.width + padding * 2;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final center = Offset(size / 2, size / 2);
    final radius = size / 2;

    canvas.drawCircle(center, radius, Paint()..color = backgroundColor);

    canvas.drawImage(
      fi.image,
      Offset((size - fi.image.width) / 2, (size - fi.image.height) / 2),
      Paint()..colorFilter = ColorFilter.mode(iconColor, BlendMode.srcIn),
    );

    final img = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );

    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'reported':
        return Colors.red;
      case 'in_progress':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  // =====================================================
  // INCIDENT FETCH
  // =====================================================

  String _buildQuery() {
    final params = <String, String>{
      'north': north.toString(),
      'south': south.toString(),
      'east': east.toString(),
      'west': west.toString(),
    };

    if (widget.categoryIds?.isNotEmpty == true) {
      params['categoryIds'] = widget.categoryIds!;
    }
    if (widget.typeIds?.isNotEmpty == true) {
      params['typeIds'] = widget.typeIds!;
    }
    if (widget.statuses?.isNotEmpty == true) {
      params['statuses'] = widget.statuses!;
    } else {
      params['statuses'] = 'reported,in_progress,completed';
    }

    // params['statuses'] = 'reported,in_progress,completed';

    String str =
        '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';

    print("--------------");
    print(str);

    return str;
  }

  void _debounceFetch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _getIncidentsMap);
  }

  Future<void> _getIncidentsMap() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      final result = await ApiService.getIncidentsMap(_buildQuery());
      if (!mounted || result == null) return;

      final raw = result['data']?['data'];
      if (raw is! List) return;

      final incidents = List<Map<String, dynamic>>.from(raw);

      final selected = _markers
          .where((m) => m.markerId.value == 'selected_location')
          .toList();

      final List<Marker> newMarkers = [...selected];

      for (final incident in incidents) {
        if (!mounted) break;

        final id = incident['id']?.toString();
        final lat = incident['latitude'];
        final lng = incident['longitude'];

        if (id == null || lat == null || lng == null) continue;

        final color = hexToColor(incident['iconColor']);
        final bg = hexToColor(incident['displayColor']);
        final iconKey = '${incident['iconName']}_$color';

        final icon =
            _iconCache[iconKey] ??
            (_iconCache[iconKey] = await getIncidentIcon(
              incident['iconName'],
              color,
              backgroundColor: bg,
            ));

        newMarkers.add(
          Marker(
            markerId: MarkerId(id),
            position: LatLng(lat, lng),
            icon: icon,
            infoWindow: InfoWindow(
              title: 'Incident $id',
              snippet: incident['description'],
            ),
            onTap: () async {
              if (!mounted || widget.mode != 'new') return;

              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => IssueReportScreen(
                    incidentId: id,
                    currentLatLng: LatLng(lat, lng),
                    mode: 'info',
                  ),
                ),
              );

              if (!mounted) return;
              _getIncidentsMap();
              _removeMarkerById('selected_location');
            },
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _markers
          ..clear()
          ..addAll(newMarkers);
      });
    } catch (e, s) {
      debugPrint('❌ getIncidentsMap error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      _isFetching = false;
    }
  }

  // =====================================================
  // LIFECYCLE
  // =====================================================

  @override
  void initState() {
    super.initState();
    _getIncidentsMap();
  }

  @override
  void didUpdateWidget(covariant GoogleMaps oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.categoryIds != oldWidget.categoryIds ||
        widget.typeIds != oldWidget.typeIds ||
        widget.statuses != oldWidget.statuses) {
      _getIncidentsMap();
    }
  }

  @override
  void didPopNext() {
    // เรียกเมื่อ pop จากหน้าอื่นกลับมาหน้านี้
    _removeMarkerById('selected_location');
  }

  void _removeMarkerById(String id) {
    _markers.removeWhere((m) => m.markerId.value == id);

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          mapType: _mapType,
          initialCameraPosition: const CameraPosition(
            target: LatLng(18.72, 98.95),
            zoom: 14,
          ),
          onMapCreated: (controller) => _mapController = controller,
          markers: _markers,
          onTap: (latLng) {
            if (widget.mode == 'new' || widget.mode == 'staff') {
              _addOrReplaceSelectedMarker(latLng);
              widget.onLocationSelected?.call(latLng);
            }
          },
          onCameraIdle: () async {
            final bounds = await _mapController?.getVisibleRegion();
            if (!mounted || bounds == null) return;

            north = bounds.northeast.latitude;
            east = bounds.northeast.longitude;
            south = bounds.southwest.latitude;
            west = bounds.southwest.longitude;

            if (widget.mode == 'new' || widget.mode == 'info') {
              _debounceFetch();
            }
          },
        ),
        Positioned(
          top: 16,
          right: 16,
          child: InkWell(
            onTap: _toggleMapType,
            child: Image.asset("assets/images/mynaui_layers-three-solid.png"),
          ),
        ),
      ],
    );
  }
}
