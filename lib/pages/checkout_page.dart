import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/models/cart_model.dart';
import 'package:roti_q/pages/pin_location_page.dart';
import 'package:roti_q/services/location_service.dart';
import 'package:roti_q/services/supabase_service.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartModel> cartItems;

  const CheckoutPage({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final GlobalKey<FormState> _formKey;
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  LatLng? _selectedLocation;
  bool _isGettingLocation = false;

  /// For default location, we set it on Jakarta, Indonesia.
  final LatLng _defaultLocation = const LatLng(-6.1751, 106.8650);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _phoneController = TextEditingController();
    _formKey = GlobalKey<FormState>();
  }

  void _updateMarkerAndAnimate(LatLng location) {
    setState(() {
      _selectedLocation = location;
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: location,
        ),
      );
    });
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(location, 16.0),
    );
  }

  Future<void> _handlePinLocation() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => PinLocationPage(
          initialPosition: _selectedLocation,
        ),
      ),
    );

    if (result != null) {
      _updateMarkerAndAnimate(result);
    }
  }

  Future<void> _handleMarkMyLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      final position = await LocationService.getCurrentPosition();
      final myLocation = LatLng(
        position.latitude,
        position.longitude,
      );
      _updateMarkerAndAnimate(myLocation);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString(),
            ),
          ),
        );
      }
    } finally {
      setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _handleCheckout() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Silakan pilih lokasi pengiriman terlebih dahulu.',
            ),
          ),
        );
        return;
      }

      final customerName = _nameController.text;
      final customerAddress = _addressController.text;
      final customerPhone = _phoneController.text;

      await SupabaseService.addOrder(
        customerName: customerName,
        customerAddress: customerAddress,
        customerPhone: customerPhone,
        customerPosition: _selectedLocation!,
        carts: widget.cartItems,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Checkout berhasil!',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16.0,
                fontWeight: FontWeight.w500,
              ),
            ),
            duration: Duration(
              seconds: 2,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.brown,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              buildFormInput(
                controller: _nameController,
                labelText: 'Nama',
                hintText: 'Masukkan nama Anda',
                validator: (val) => val!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              buildFormInput(
                controller: _addressController,
                labelText: 'Alamat',
                hintText: 'Masukkan alamat Anda',
                validator: (val) => val!.isEmpty ? 'Alamat tidak boleh kosong' : null,
              ),
              buildFormInput(
                controller: _phoneController,
                labelText: 'Nomor Telepon',
                hintText: 'Masukkan nomor telepon Anda',
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? 'Nomor telepon tidak boleh kosong' : null,
              ),
              buildMapView(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildCheckoutButton(),
    );
  }

  Widget buildMapView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16.0,
        16.0,
        16.0,
        8.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Pilih Lokasi Anda',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                children: [
                  GoogleMap(
                    markers: _markers,
                    onMapCreated: (controller) => _mapController = controller,
                    zoomControlsEnabled: false,
                    initialCameraPosition: CameraPosition(
                      target: _selectedLocation ?? _defaultLocation,
                      zoom: 14.0,
                    ),
                  ),
                  if (_isGettingLocation)
                    Container(
                      color: Colors.white.withAlpha(200),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brown,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          IntrinsicHeight(
            child: Row(
              children: <Widget>[
                InkWell(
                  onTap: _handlePinLocation,
                  borderRadius: BorderRadius.circular(8.0),
                  child: Ink(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(
                        color: AppColors.brown,
                        width: 2.0,
                      ),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: AppColors.brown,
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: InkWell(
                    onTap: _handleMarkMyLocation,
                    borderRadius: BorderRadius.circular(8.0),
                    child: Ink(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.brown,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: const Center(
                        child: Text(
                          'Tandai Lokasi Saya',
                          style: TextStyle(
                            fontSize: 16.0,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCheckoutButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16.0,
        8.0,
        16.0,
        24.0,
      ),
      child: ElevatedButton(
        onPressed: _handleCheckout,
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
          'Checkout',
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget buildFormInput({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            labelText,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8.0),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 10.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
