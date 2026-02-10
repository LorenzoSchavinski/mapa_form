import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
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
      title: 'Map Form',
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
  bool _isLineMode = false;
  bool _isRectangleMode = false;

  List<MonitoredPoint> myPoints = [
    MonitoredPoint(
      position: LatLng(-30.042996, -51.213065),
      description: "Ponto 1",
      type: "Test",
      active: true,
      title: "Titulo 1",
    ),
  ];
  final List<LatLng> _activeDrawingPoints = [];
  final List<List<LatLng>> _savedLines = [];
  final List<List<LatLng>> _savedPolygons = [];
  final List<LatLng> _activeDrawingPolygonPoints = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: SpeedDial(
        icon: Icons.menu,
        activeIcon: Icons.close,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        spacing: 12,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.timeline),
            backgroundColor: _isLineMode ? Colors.green : Colors.white,
            label: 'Line Mode',
            onTap: lineMode,
          ),
          SpeedDialChild(
            child: const Icon(Icons.crop_square),
            backgroundColor: _isRectangleMode ? Colors.green : Colors.white,
            label: 'Rectangle Mode',
            onTap: rectangleMode,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(-30.0346, -51.2177),
              initialZoom: 13.0,
              onTap: (tapPosition, point) {
                if (_isLineMode) {
                  setState(() {
                    _activeDrawingPoints.add(point);
                  });
                } else if (_isRectangleMode) {
                  setState(() {
                    _activeDrawingPolygonPoints.add(point);
                  });
                } else {
                  managePoint(clickedPosition: point);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.exemplo.app',
              ),

              PolygonLayer(
                polygons: [
                  ..._savedPolygons.map(
                    (points) => Polygon(
                      points: points,
                      color: Colors.green.withOpacity(0.3),
                      borderColor: Colors.green,
                      borderStrokeWidth: 2,
                      isFilled: true,
                    ),
                  ),

                  if (_isRectangleMode &&
                      _activeDrawingPolygonPoints.length >= 2)
                    Polygon(
                      points: _createRectangleFromPoints(
                        _activeDrawingPolygonPoints,
                      ),
                      color: Colors.blue.withOpacity(0.3),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 2,
                      isFilled: true,
                    ),
                ],
              ),

              PolylineLayer(
                polylines: [
                  ..._savedLines.map(
                    (points) => Polyline(
                      points: points,
                      color: Colors.red,
                      strokeWidth: 4.0,
                    ),
                  ),

                  if (_activeDrawingPoints.isNotEmpty)
                    Polyline(
                      points: _activeDrawingPoints,
                      color: Colors.blue,
                      strokeWidth: 4.0,
                    ),
                ],
              ),

              MarkerLayer(
                markers: myPoints.map((point) {
                  return Marker(
                    point: point.position,
                    width: 60,
                    height: 60,
                    child: GestureDetector(
                      onTap: () {
                        if (_isLineMode) {
                          setState(() {
                            _activeDrawingPoints.add(point.position);
                          });
                        } else if (_isRectangleMode) {
                          setState(() {
                            _activeDrawingPolygonPoints.add(point.position);
                          });
                        } else {
                          managePoint(existingPoint: point);
                        }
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
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          if (_isLineMode || _isRectangleMode)
            Positioned(
              top: 16,
              right: 16,
              child: Row(
                children: [
                  FloatingActionButton(
                    mini: false,
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    onPressed: _finishDrawing,
                    child: const Icon(Icons.save),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    mini: false,
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    onPressed: cancel,
                    child: const Icon(Icons.cancel),
                  ),
                ],
              ),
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

  void lineMode() {
    setState(() {
      _isLineMode = !_isLineMode;
      if (_isLineMode) {
        _isRectangleMode = false;
        _activeDrawingPoints.clear();
        _activeDrawingPolygonPoints.clear();
      }
    });
  }

  void rectangleMode() {
    setState(() {
      _isRectangleMode = !_isRectangleMode;
      if (_isRectangleMode) {
        _isLineMode = false;
        _activeDrawingPolygonPoints.clear();
        _activeDrawingPoints.clear();
      }
    });
  }

  void cancel() {
    setState(() {
      _activeDrawingPoints.clear();
      _isLineMode = false;
      _isRectangleMode = false;
      _activeDrawingPolygonPoints.clear();
    });
  }

  void _finishDrawing() {
    if (_activeDrawingPoints.isEmpty && _activeDrawingPolygonPoints.isEmpty) {
      return;
    }

    if (_isLineMode) {
      if (_activeDrawingPoints.length < 2) return;

      setState(() {
        _savedLines.add(List.from(_activeDrawingPoints));
        _activeDrawingPoints.clear();
        _isLineMode = false;
      });
    } else if (_isRectangleMode) {
      List<LatLng>? rectanglePoints;
      try {
        rectanglePoints = _createRectangleFromPoints(
          _activeDrawingPolygonPoints,
        );
      } catch (e) {
        print("Error creating rectangle: $e");
        return;
      }
      setState(() {
        _savedPolygons.add(rectanglePoints!);
        _activeDrawingPolygonPoints.clear();
        _isRectangleMode = false;
      });
    }
  }

  List<LatLng> _createRectangleFromPoints(List<LatLng> points) {
    if (points.length < 2) return [];
    final p1 = points[0];
    final p2 = points[1];
    return [
      LatLng(p1.latitude, p1.longitude), //ESQUERDA CIMA
      LatLng(p1.latitude, p2.longitude), //DIREITA CIMA
      LatLng(p2.latitude, p2.longitude), //DIREITA BAIXO
      LatLng(p2.latitude, p1.longitude), //ESQUERDA BAIXO
      LatLng(p1.latitude, p1.longitude), // Close the rectangle
    ];
  }
}
