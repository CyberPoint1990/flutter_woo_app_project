import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../viewmodels/address_viewmodel.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pincode = TextEditingController();

  double lat = 0;
  double lng = 0;

  String label = "home";
  bool isDefault = false;

  bool loading = false;
  bool fetchingLocation = true; // Added to show location loader safely

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  /// 📍 SAFE GPS Location Fetch
  Future<void> _loadLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception("Location services are disabled.");
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("Location permission denied.");
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception("Location permission permanently denied.");
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      lat = position.latitude;
      lng = position.longitude;

      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        if (mounted) {
          setState(() {
            address.text = place.street ?? "";
            city.text = place.locality ?? "";
            state.text = place.administrativeArea ?? "";
            pincode.text = place.postalCode ?? "";
          });
        }
      }
    } catch (e) {
      debugPrint("Location Fetch Error: $e");
      // Agar location fail hoti hai, toh error dikhane ke bajaye
      // user ko manually type karne denge.
    } finally {
      if (mounted) {
        setState(() {
          fetchingLocation = false;
        });
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    city.dispose();
    state.dispose();
    pincode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Address"),
        centerTitle: true,
      ),
      body: fetchingLocation
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Fetching your location..."),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field(name, "Full Name"),
                    _field(phone, "Phone", isPhone: true),

                    _field(address, "House / Street"),
                    _field(city, "City"),
                    _field(state, "State"),
                    _field(pincode, "Pincode", isNumber: true),

                    const SizedBox(height: 15),

                    /// LABEL
                    DropdownButtonFormField<String>(
                      value: label,
                      items: const [
                        DropdownMenuItem(
                          value: "home",
                          child: Text("Home"),
                        ),
                        DropdownMenuItem(
                          value: "office",
                          child: Text("Office"),
                        ),
                        DropdownMenuItem(
                          value: "other",
                          child: Text("Other"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          label = value!;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: "Address Label",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// DEFAULT ADDRESS
                    SwitchListTile(
                      value: isDefault,
                      onChanged: (v) {
                        setState(() {
                          isDefault = v;
                        });
                      },
                      title: const Text("Set as default address"),
                      contentPadding: EdgeInsets.zero,
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.primary,
                          foregroundColor: color.onPrimary, // Text color fix
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: loading ? null : _saveAddress,
                        child: loading
                            ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: color.onPrimary,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Save Address",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    )
                  ],
                ),
              ),
            ),
    );
  }

  /// SAVE ADDRESS API CALL
  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
    });

    try {
      final body = {
        "name": name.text,
        "phone": phone.text,
        "address": address.text,
        "city": city.text,
        "state": state.text,
        "pincode": pincode.text,
        "lat": lat,
        "lng": lng,
        "label": label,
        "is_default": isDefault
      };

      await context.read<AddressViewModel>().addAddress(body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Address added successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to save address: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Widget _field(TextEditingController controller, String label,
      {bool isPhone = false, bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: isPhone
            ? TextInputType.phone
            : isNumber
                ? TextInputType.number
                : TextInputType.text,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Enter $label";
          }
          if (isPhone && value.length < 10) {
            return "Enter a valid 10-digit phone number";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }
}