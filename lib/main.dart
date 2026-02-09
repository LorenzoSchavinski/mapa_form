import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mapa_form/mapa_form_dialog.dart';

import 'monitored_point.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mapa Form',
      theme: ThemeData(useMaterial3: true),
      home: const MapaPage(),
    );
  }
}

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  List<MonitoredPoint> myPoints = [
    MonitoredPoint(
      position: LatLng(-30.042996, -51.213065),
      description: "Ponto 1",
      type: "Ponto fixo",
      active: true,
      title: "Título 1",
    ),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(-30.0346, -51.2177),
          initialZoom: 13.0,
          onTap: (tapPosition, point) {
            print("cliquei em $point");
            managePoint(clickedPosition: point);
            // _openForms(point, null);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.exemplo.app',
          ),

          MarkerLayer(
            markers: myPoints.map((point) {
              return Marker(
                point: point.position,
                width: 60,
                height: 60,
                child: GestureDetector(
                  onTap: () {
                    managePoint(existingPoint: point);
                  },
                  child: Column(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: point.active ? Colors.red : Colors.grey,
                        size: 40,
                      ),
                      Text(
                        point.title,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          backgroundColor: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> managePoint({
    MonitoredPoint? existingPoint,
    LatLng? clickedPosition,
  }) async {
    final MonitoredPoint? resultado = await showDialog(
      context: context,
      builder: (context) => PontoFormDialog(
        pointForEdit: existingPoint,
        clickedPosition: clickedPosition,
      ),
    );
    if (resultado == null) return;
    setState(() {
      if (existingPoint != null) {
        existingPoint.title = resultado.title;
        existingPoint.description = resultado.description;
        existingPoint.type = resultado.type;
        existingPoint.active = resultado.active;
      } else {
        myPoints.add(resultado);
      }
    });
  }
}
