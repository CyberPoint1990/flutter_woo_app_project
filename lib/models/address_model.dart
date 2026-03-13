class AddressModel {

  final int id;
  final String name;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String label;
  final double lat;
  final double lng;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.label,
    required this.lat,
    required this.lng,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {

    return AddressModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      label: json['label'],
      lat: double.parse(json['lat']),
      lng: double.parse(json['lng']),
      isDefault: json['is_default'] == 1,
    );

  }
}