import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/places_api.dart';

class PlacesListScreen extends StatefulWidget {
  const PlacesListScreen({super.key});

  @override
  State<PlacesListScreen> createState() => _PlacesListScreenState();
}

class _PlacesListScreenState extends State<PlacesListScreen> {
  final PlacesApi _api = PlacesApi();
  late Future<List<Place>> _futurePlaces;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  void _loadPlaces() {
    setState(() {
      _futurePlaces = _api.getPlaces();
    });
  }

  Future<void> _refresh() async {
    _loadPlaces();
    await _futurePlaces;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Listado de lugares")),
      body: FutureBuilder<List<Place>>(
        future: _futurePlaces,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else {
            final places = snapshot.data ?? [];
            if (places.isEmpty) {
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  children: const [
                    SizedBox(height: 150),
                    Center(child: Text("No hay lugares. Usa 'Agregar lugar'.")),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                itemCount: places.length,
                itemBuilder: (context, index) {
                  final p = places[index];
                  return ListTile(
                    title: Text(p.name),
                    subtitle: Text(p.description),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.map),
                          onPressed: () {
                            Navigator.pushNamed(context, '/map', arguments: p);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            // Confirm delete
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text("Eliminar"),
                                content: Text("¿Eliminar '${p.name}'?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("No")),
                                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Sí")),
                                ],
                              ),
                            );
                            if (ok == true) {
                              try {
                                await _api.deletePlace(p.id);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Eliminado")));
                                _loadPlaces();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.map_outlined),
        tooltip: "Ver todos en mapa",
        onPressed: () async {
          final places = await _api.getPlaces();
          if (places.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No hay lugares para mostrar")));
            return;
          }
          Navigator.pushNamed(context, '/map', arguments: places);
        },
      ),
    );
  }
}
