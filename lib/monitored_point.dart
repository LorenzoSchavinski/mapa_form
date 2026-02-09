import 'package:latlong2/latlong.dart';

class MonitoredPoint {
  final LatLng position;
  String description;
  String type;
  bool active;
  String title;

  MonitoredPoint({
    required this.position,
    required this.description,
    required this.type,
    required this.active,
    required this.title,
  });
}
