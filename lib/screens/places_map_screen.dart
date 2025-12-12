import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/place.dart';

class PlacesMapScreen extends StatefulWidget {
  final List<Place> places;
  const PlacesMapScreen({super.key, required this.places});

  @override
  State<PlacesMapScreen> createState() => _PlacesMapScreenState();
}

class _PlacesMapScreenState extends State<PlacesMapScreen> {
  GoogleMapController? _mapController;
  late final Set<Marker> _markers;
  late CameraPosition _initialCamera;

  @override
  void initState() {
    super.initState();
    _markers = widget.places.map((p) {
      return Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.lat, p.lng),
        infoWindow: InfoWindow(title: p.name, snippet: p.description),
      );
    }).toSet();

    // Centro: promedio simple
    double avgLat = widget.places.map((p) => p.lat).reduce((a,b) => a+b) / widget.places.length;
    double avgLng = widget.places.map((p) => p.lng).reduce((a,b) => a+b) / widget.places.length;

    _initialCamera = CameraPosition(target: LatLng(avgLat, avgLng), zoom: 14);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mapa"),
      ),
      body: GoogleMap(
        initialCameraPosition: _initialCamera,
        markers: _markers,
        onMapCreated: (c) => _mapController = c,
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
      ),
    );
  }
}
