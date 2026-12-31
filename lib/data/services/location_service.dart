import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Result of a successful GPS fix, optionally enriched with a
/// human-readable address via reverse geocoding.
class CapturedLocation {
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final DateTime timestamp;

  /// Best-effort human-readable address (e.g. "NH-48, Sector 12, Gurugram").
  /// Null if reverse geocoding failed or returned nothing — the record can
  /// still fall back to displaying raw coordinates.
  final String? address;

  const CapturedLocation({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.accuracyMeters,
    this.address,
  });

  /// A compact "lat, lng" string suitable for storage/display when no
  /// street address is available.
  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  /// The best label to show an officer: street address when we have one,
  /// otherwise raw coordinates.
  String get displayLabel => address ?? coordinatesLabel;
}

/// Thrown when location can't be captured — carries a user-facing reason
/// so the UI can show something more useful than a generic failure.
class LocationCaptureException implements Exception {
  final String message;
  const LocationCaptureException(this.message);

  @override
  String toString() => message;
}

/// Wraps device GPS + reverse geocoding behind a single call so the rest
/// of the app doesn't need to know about permission plumbing.
///
/// Every [EvidenceRecord] is expected to carry an objective, device-sourced
/// location — never a manually typed one — so this service intentionally
/// exposes no way to fabricate a [CapturedLocation].
class LocationService {
  /// Requests permission (if needed) and returns the officer's current
  /// GPS position, reverse-geocoded into a street address where possible.
  ///
  /// Throws [LocationCaptureException] with a message safe to show
  /// directly in the UI if location services are off, permission is
  /// denied, or the device fails to produce a fix.
  Future<CapturedLocation> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationCaptureException(
        'Location services are turned off on this device. Enable GPS to '
            'auto-tag this record.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationCaptureException(
          'Location permission denied. Grant location access to auto-tag '
              'this record.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationCaptureException(
        'Location permission is permanently denied. Enable it from app '
            'settings to auto-tag this record.',
      );
    }

    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    final address = await _reverseGeocode(
      position.latitude,
      position.longitude,
    );

    return CapturedLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      timestamp: DateTime.now(),
      address: address,
    );
  }

  /// Best-effort reverse geocode. Returns null instead of throwing —
  /// a missing street address should never block saving an evidence
  /// record when raw coordinates are already captured.
  Future<String?> _reverseGeocode(double lat, double lng) async {
    try {
      // Direct call using the package's global helper function
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;
      final parts = [
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
        p.postalCode,
      ].where((part) => part != null && part.trim().isNotEmpty).toList();
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }
}