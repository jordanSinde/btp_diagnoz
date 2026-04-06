import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final String ville;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.ville,
  });
}

class LocationService {
  Future<LocationData> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return _getDefaultCameroonLocation();
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return _getDefaultCameroonLocation();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return _getDefaultCameroonLocation();
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      String ville = await _getCityName(position.latitude, position.longitude);

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        ville: ville,
      );
    } catch (e) {
      print('Erreur localisation: $e');
      return _getDefaultCameroonLocation();
    }
  }

  Future<String> _getCityName(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        return place.locality ??
               place.subAdministrativeArea ??
               _getCameroonCityFromCoordinates(latitude, longitude);
      }
    } catch (e) {
      print('Erreur geocoding: $e');
    }

    return _getCameroonCityFromCoordinates(latitude, longitude);
  }

  String _getCameroonCityFromCoordinates(double lat, double lon) {
    final cities = [
      {'name': 'Douala', 'lat': 4.0511, 'lon': 9.7679},
      {'name': 'Yaoundé', 'lat': 3.8480, 'lon': 11.5021},
      {'name': 'Garoua', 'lat': 9.3265, 'lon': 13.3947},
      {'name': 'Bafoussam', 'lat': 5.4781, 'lon': 10.4178},
      {'name': 'Bamenda', 'lat': 5.9631, 'lon': 10.1591},
      {'name': 'Maroua', 'lat': 10.5913, 'lon': 14.3159},
      {'name': 'Ngaoundéré', 'lat': 7.3167, 'lon': 13.5833},
      {'name': 'Bertoua', 'lat': 4.5770, 'lon': 13.6839},
      {'name': 'Kribi', 'lat': 2.9391, 'lon': 9.9077},
      {'name': 'Limbé', 'lat': 4.0239, 'lon': 9.1906},
    ];

    String closestCity = 'Cameroun';
    double minDistance = double.infinity;

    for (var city in cities) {
      double distance = _calculateDistance(
        lat,
        lon,
        city['lat'] as double,
        city['lon'] as double,
      );

      if (distance < minDistance) {
        minDistance = distance;
        closestCity = city['name'] as String;
      }
    }

    return closestCity;
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  LocationData _getDefaultCameroonLocation() {
    return LocationData(
      latitude: 3.8480,
      longitude: 11.5021,
      ville: 'Yaoundé',
    );
  }
}
