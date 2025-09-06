import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapSelectionScreen extends StatefulWidget {
  const MapSelectionScreen({Key? key}) : super(key: key);

  @override
  State<MapSelectionScreen> createState() => _MapSelectionScreenState();
}

class _MapSelectionScreenState extends State<MapSelectionScreen> {
  gmaps.LatLng _initialPosition = const gmaps.LatLng(33.5138, 36.2765);

  gmaps.LatLng? _selectedPosition;
  final Set<gmaps.Marker> _markers = {};

  void _onGoogleMapTapped(gmaps.LatLng position) {
    setState(() {
      _selectedPosition = position;
      _markers.clear();
      _markers.add(
        gmaps.Marker(
          markerId: const gmaps.MarkerId('selected-location'),
          position: _selectedPosition!,
          infoWindow: const gmaps.InfoWindow(title: 'الموقع المختار'),
          icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
              gmaps.BitmapDescriptor.hueAzure),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('اختر الموقع (Desktop)'),
          actions: [
            if (_selectedPosition != null)
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: () {
                  Get.back(result: _selectedPosition);
                },
              ),
          ],
        ),
        body: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(
                _initialPosition.latitude, _initialPosition.longitude),
            initialZoom: 12,
            onTap: (tapPosition, latLng) {
              setState(() {
                _selectedPosition =
                    gmaps.LatLng(latLng.latitude, latLng.longitude);
              });
            },
          ),
          children: [
            TileLayer(
              urlTemplate:
              "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
              subdomains: const ['a', 'b', 'c'],
            ),
            if (_selectedPosition != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(_selectedPosition!.latitude,
                        _selectedPosition!.longitude),
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      size: 40,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
          ],
        ),
        floatingActionButton: _selectedPosition != null
            ? FloatingActionButton.extended(
          onPressed: () {
            Get.back(result: _selectedPosition);
          },
          label: const Text('تأكيد الموقع'),
          icon: const Icon(Icons.check),
        )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      );
    }

    // Mobile platforms (Android / iOS)
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر الموقع (Mobile)'),
        actions: [
          if (_selectedPosition != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                Get.back(result: _selectedPosition);
              },
            ),
        ],
      ),
      body: gmaps.GoogleMap(
        initialCameraPosition: gmaps.CameraPosition(
          target: _initialPosition,
          zoom: 12,
        ),
        onTap: _onGoogleMapTapped,
        markers: _markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
      floatingActionButton: _selectedPosition != null
          ? FloatingActionButton.extended(
        onPressed: () {
          Get.back(result: _selectedPosition);
        },
        label: const Text('تأكيد الموقع'),
        icon: const Icon(Icons.check),
      )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
