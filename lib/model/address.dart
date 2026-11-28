import 'dart:core';
import 'package:flutter_nano_ffi/flutter_nano_ffi.dart';

// Object to represent an account address or address URI, and provide useful utilities
class Address {
  String? _address;
  String? _amount;

  Address(String? value) {
    _parseAddressString(value);
  }

  String? get address => _address;

  String? get amount => _amount;

  String? getShortString() {
    String? address = _address;
    if (address == null || address.length < 64) return null;
    return address.substring(0, 11) +
        "..." +
        address.substring(address.length - 6);
  }

  String? getShorterString() {
    String? address = _address;
    if (address == null || address.length < 64) return null;
    return address.substring(0, 9) +
        "..." +
        address.substring(address.length - 4);
  }

  bool isValid() {
    String? address = _address;
    return address == null
        ? false
        : NanoAccounts.isValid(NanoAccountType.NANO, address);
  }

  void _parseAddressString(String? value) {
    if (value != null) {
      value = value.toLowerCase();
      _address = NanoAccounts.findAccountInString(
          NanoAccountType.NANO, value.replaceAll("\n", ""));
      var split = value.split(':');
      if (split.length > 1) {
        Uri? uri = Uri.tryParse(value);
        String? amountParam = uri?.queryParameters['amount'];
        if (amountParam != null) {
          BigInt? amount = BigInt.tryParse(amountParam);
          if (amount != null) {
            _amount = amount.toString();
          }
        }
      }
    }
  }
}
