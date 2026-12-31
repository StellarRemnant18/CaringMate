import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> {
  Position? _position;
  bool _loadingLocation = false;
  String _status = 'Location has not been retrieved yet.';

  Future<Position?> _getLocation() async {
    if (_loadingLocation) return null;

    setState(() {
      _loadingLocation = true;
      _status = 'Checking location permissions...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          _status = 'Location services are turned off.';
        });
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          _status = 'Location permission was denied.';
        });
        return null;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _status =
              'Location permission is permanently denied. '
              'Enable it in app settings.';
        });
        return null;
      }

      setState(() {
        _status = 'Retrieving your current location...';
      });

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return null;

      setState(() {
        _position = position;
        _status = 'Current location retrieved successfully.';
      });

      return position;
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Could not retrieve location: $e';
        });
      }
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _loadingLocation = false;
        });
      }
    }
  }

  Future<void> _callEmergencyNumber() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Call emergency number 112?'),
        content: const Text(
          'This will open your phone dialler with 112. '
          'Review the number and place the call yourself '
          'only if there is a genuine emergency.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Open dialler'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final uri = Uri(scheme: 'tel', path: '112');
      final opened = await launchUrl(uri);

      if (!opened && mounted) {
        _showMessage('Could not open the phone dialler.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Could not open the phone dialler.');
      }
    }
  }

  Future<void> _shareLocation() async {
    final position = _position ?? await _getLocation();

    if (!mounted || position == null) return;

    final latitude = position.latitude;
    final longitude = position.longitude;

    final mapLink =
        'https://www.google.com/maps/search/?api=1&query='
        '$latitude,$longitude';

    final message =
        'My current location (retrieved by CaringMate):\n'
        'Latitude: $latitude\n'
        'Longitude: $longitude\n'
        'Map: $mapLink\n\n'
        'Please contact me if assistance is needed.';

    try {
      await SharePlus.instance.share(ShareParams(text: message));
    } catch (_) {
      if (mounted) {
        _showMessage('Could not open the sharing interface.');
      }
    }
  }

  Future<void> _openLocationSettings() async {
    await Geolocator.openAppSettings();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency SOS')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.shade100),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.emergency_rounded,
                    size: 64,
                    color: Colors.red.shade700,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Emergency assistance',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B0000),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'If you are in immediate danger in India, '
                    'you can use the emergency number 112.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Color(0xFF424242)),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.red.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _callEmergencyNumber,
                      icon: const Icon(Icons.call),
                      label: const Text('Open emergency dialler · 112'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Location sharing',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _status,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    if (_position != null) ...[
                      const SizedBox(height: 12),
                      Text('Latitude: ${_position!.latitude}'),
                      Text('Longitude: ${_position!.longitude}'),
                      Text(
                        'Accuracy: '
                        '${_position!.accuracy.toStringAsFixed(1)} metres',
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _loadingLocation ? null : _getLocation,
                        icon: _loadingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location),
                        label: Text(
                          _loadingLocation
                              ? 'Getting location...'
                              : 'Get current location',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _loadingLocation ? null : _shareLocation,
                        icon: const Icon(Icons.share),
                        label: const Text('Share my location'),
                      ),
                    ),
                    TextButton(
                      onPressed: _openLocationSettings,
                      child: const Text('Open app location settings'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Important: CaringMate does not contact emergency services automatically. '
              'Opening the dialler does not place a call, '
              'and opening the sharing interface does not '
              'send a message. You must complete these actions '
              'yourself. Do not rely on this prototype as an '
              'emergency dispatch service.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
