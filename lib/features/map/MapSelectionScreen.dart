// في ملف: map_selection_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapSelectionScreen extends StatefulWidget {
  const MapSelectionScreen({Key? key}) : super(key: key);

  @override
  State<MapSelectionScreen> createState() => _MapSelectionScreenState();
}

class _MapSelectionScreenState extends State<MapSelectionScreen> {
  // موقع افتراضي (الرياض)
  static const LatLng _initialPosition = LatLng(24.7136, 46.6753);

  LatLng? _selectedPosition;
  final Set<Marker> _markers = {};

  void _onMapTapped(LatLng position) {
    setState(() {
      _selectedPosition = position;
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected-location'),
          position: _selectedPosition!,
          infoWindow: const InfoWindow(title: 'الموقع المختار'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر الموقع'),
        actions: [
          // زر لتأكيد الاختيار
          if (_selectedPosition != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                // إرجاع الموقع المختار للشاشة السابقة
                Get.back(result: _selectedPosition);
              },
            ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: _initialPosition,
          zoom: 12,
        ),
        onTap: _onMapTapped,
        markers: _markers,
        myLocationEnabled: true, // يظهر موقع المستخدم الحالي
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