import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPickerPage extends StatefulWidget {

  const MapPickerPage({super.key});

  @override
  State<MapPickerPage> createState() =>
      _MapPickerPageState();
}

class _MapPickerPageState
    extends State<MapPickerPage> {

  LatLng selectedLocation =
      const LatLng(28.6139, 77.2090);

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Select Location"),
      ),

      body: Stack(
        children: [

          GoogleMap(

            initialCameraPosition:
                CameraPosition(
              target: selectedLocation,
              zoom: 15,
            ),

            onTap: (LatLng position) {

              setState(() {
                selectedLocation = position;
              });
            },

            markers: {
              Marker(
                markerId: const MarkerId("location"),
                position: selectedLocation,
              )
            },
          ),

          Positioned(

            bottom: 30,
            left: 20,
            right: 20,

            child: ElevatedButton(

              onPressed: () {

                Navigator.pop(
                    context, selectedLocation);
              },

              child: const Text(
                  "Confirm Location"),
            ),
          )
        ],
      ),
    );
  }
}