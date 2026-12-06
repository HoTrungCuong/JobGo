import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  final List<Map<String, String>> jobs;

  const MapPage({super.key, required this.jobs});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();

  // Mặc định TP.HCM
  LatLng _currentPosition = const LatLng(10.8231, 106.6297);

  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    await _getCurrentLocation();
    _loadJobs();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        debugPrint("Người dùng chưa cấp quyền vị trí");
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint("Quyền vị trí bị từ chối vĩnh viễn");
        await Geolocator.openAppSettings();
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final LatLng newPos = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _currentPosition = newPos;

        _markers.add(
          Marker(
            markerId: const MarkerId("current"),
            position: newPos,
            infoWindow: const InfoWindow(title: "Bạn đang ở đây"),
          ),
        );
      });

      if (_controller.isCompleted) {
        final GoogleMapController controller = await _controller.future;
        controller.animateCamera(
          CameraUpdate.newLatLngZoom(newPos, 14),
        );
      }
    } catch (e) {
      debugPrint("Lỗi lấy vị trí hiện tại: $e");
    }
  }

  LatLng _getLatLngFromLocation(String location) {
    switch (location) {
      case "Hà Nội":
        return const LatLng(21.0285, 105.8542);

      case "Hồ Chí Minh":
      case "TP.HCM":
      case "TP Hồ Chí Minh":
        return const LatLng(10.8231, 106.6297);

      default:
        return _currentPosition;
    }
  }

  void _loadJobs() {
    for (var job in widget.jobs) {
      final String title = job["title"] ?? "Tin tuyển dụng";
      final String company = job["company"] ?? "Công ty";
      final String location = job["location"] ?? "";

      final LatLng pos = _getLatLngFromLocation(location);

      _markers.add(
        Marker(
          markerId: MarkerId(title),
          position: pos,
          infoWindow: InfoWindow(
            title: title,
            snippet: company,
          ),
        ),
      );
    }

    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 12,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onMapCreated: (GoogleMapController controller) {
              if (!_controller.isCompleted) {
                _controller.complete(controller);
              }

              controller.animateCamera(
                CameraUpdate.newLatLngZoom(_currentPosition, 14),
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}