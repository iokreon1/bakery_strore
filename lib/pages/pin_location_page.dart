import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/services/location_service.dart';

class PinLocationPage extends StatefulWidget {
  final LatLng? initialPosition;

  const PinLocationPage({super.key, this.initialPosition});

  @override
  State<PinLocationPage> createState() => _PinLocationPageState();
}

class _PinLocationPageState extends State<PinLocationPage> {
  GoogleMapController? _mapController;
  LatLng? _pickedLocation;
  bool _isLoading = true;

  /// For default position, we set it on Jakarta, Indonesia.
  final LatLng _defaultPosition = const LatLng(
    -6.1753924,
    106.8271528,
  );

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    if (widget.initialPosition != null) {
      setState(() {
        _pickedLocation = widget.initialPosition;
        _isLoading = false;
      });
      return;
    }

    try {
      final position = await LocationService.getCurrentPosition();
      setState(() {
        _pickedLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _pickedLocation = _defaultPosition;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _onCameraMove(CameraPosition position) {
    setState(() {
      _pickedLocation = position.target;
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: AppColors.brown))
          else
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _pickedLocation ?? _defaultPosition,
                zoom: 16.0,
              ),
              onMapCreated: (controller) => _mapController = controller,
              onCameraMove: _onCameraMove,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 48.0),
              child: Icon(
                Icons.location_pin,
                size: 48,
                color: Colors.red,
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 16,
            child: FloatingActionButton(
              onPressed: () => Navigator.pop(context),
              backgroundColor: Colors.white,
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.brown,
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _pickedLocation == null ? null : () => Navigator.pop(context, _pickedLocation),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brown,
                foregroundColor: AppColors.white,
                minimumSize: const Size(
                  double.infinity,
                  kMinInteractiveDimension,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text(
                'Konfirmasi Lokasi',
                style: TextStyle(
                  fontSize: 18.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
