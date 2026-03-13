import 'package:flutter/material.dart';
import 'package:woo/core/services/address_service.dart';
import '../models/address_model.dart';

class AddressViewModel extends ChangeNotifier {

  final AddressService service = AddressService();

  List<AddressModel> addresses = [];

  AddressModel? selectedAddress;

  bool loading = false;

  /// LOAD ADDRESSES
  Future loadAddresses() async {

    try {

      loading = true;
      notifyListeners();

      final data = await service.getAddresses();

      addresses = (data["data"] as List)
          .map((e) => AddressModel.fromJson(e))
          .toList();

      /// default address auto select
      try {
        selectedAddress =
            addresses.firstWhere((a) => a.isDefault == true);
      } catch (e) {
        if (addresses.isNotEmpty) {
          selectedAddress = addresses.first;
        }
      }

    } catch (e) {

      debugPrint("Address Load Error: $e");

    } finally {

      loading = false;
      notifyListeners();

    }

  }

  /// SELECT ADDRESS (Checkout)
  void selectAddress(AddressModel address) {

    selectedAddress = address;

    notifyListeners();

  }

  /// ADD ADDRESS
  Future addAddress(Map body) async {

    try {

      await service.addAddress(body);

      await loadAddresses();

    } catch (e) {

      debugPrint("Add Address Error: $e");

    }

  }

  /// DELETE ADDRESS
  Future deleteAddress(int id) async {

    try {

      await service.deleteAddress(id);

      await loadAddresses();

    } catch (e) {

      debugPrint("Delete Address Error: $e");

    }

  }

  /// SET DEFAULT ADDRESS
  Future setDefault(int id) async {

    try {

      await service.setDefault(id);

      await loadAddresses();

    } catch (e) {

      debugPrint("Set Default Error: $e");

    }

  }

}