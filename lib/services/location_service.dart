import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

/// A utility class to handle location-related functionalities.
class LocationService {
  /// Checks location permission and requests it if denied.
  /// Returns true if permission is granted, false otherwise.
  static Future<bool> _handlePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return false;
    }
    return true;
  }

  /// Fetches the current device's geographical position.
  ///
  /// Returns a [Position] object on success.
  /// Throws an [Exception] with a user-friendly message on failure,
  /// such as when permissions are denied or the service is disabled.
  static Future<Position> getCurrentPosition() async {
    final hasPermission = await _handlePermission();

    if (!hasPermission) {
      throw Exception('Izin lokasi ditolak. Silakan aktifkan izin lokasi untuk aplikasi ini.');
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
    } catch (e) {
      debugPrint('Error getting current location: $e');
      throw Exception('Gagal mendapatkan lokasi saat ini. Pastikan layanan lokasi Anda aktif.');
    }
  }
}
