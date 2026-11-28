import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:json_annotation/json_annotation.dart';
import 'package:flutter_nano_ffi/flutter_nano_ffi.dart';
import 'package:manta_dart/messages.dart';

import 'package:natrium_wallet_flutter/network/model/block_types.dart';

part 'state_block.g.dart';

/// For running in an isolate, needs to be top-level function
StateBlock stateBlockFromJson(String contents) {
  return StateBlock.fromJson(json.decode(contents));
} 

@JsonSerializable()
class StateBlock {
  @JsonKey(name:'type')
  String type;

  @JsonKey(name:'previous')
  String previous;

  @JsonKey(name:'account')
  String account;

  @JsonKey(name:'representative')
  String representative;

  @JsonKey(name:'balance')
  String? balance;

  @JsonKey(name:'link')
  String link;

  @JsonKey(name:'signature')
  String? signature;

  @JsonKey(includeFromJson: false, includeToJson: false)
  String? hash;

  // Private key is only included on this object for seed sweeping requests
  @JsonKey(includeFromJson: false, includeToJson: false)
  String? privKey;

  // Represents the amount this block intends to send
  // should be used to calculate balance after this send
  @JsonKey(includeFromJson: false, includeToJson: false)
  String? sendAmount;
  // Represents subtype of this block: send/receive/change/openm
  @JsonKey(includeFromJson: false, includeToJson: false)
  String? subType;
  // Represents local currency value of this TX
  @JsonKey(includeFromJson: false, includeToJson: false)
  String? localCurrencyValue;
  // Represents a manta TX
  @JsonKey(includeFromJson: false, includeToJson: false)
  PaymentRequestMessage? paymentRequest;

  /// StateBlock constructor.
  /// subtype is one of "send", "receive", "change", "open"
  /// In the case of subtype == "send" or subtype == "receive", 
  /// then balance should be send amount (not balance after send).
  /// This is by design of this app, where we get previous balance in a server request 
  /// and update it later before signing
  StateBlock({String? subtype, required this.previous, required this.representative,
              required String balance, required this.link, required this.account,
              this.privKey, this.localCurrencyValue, this.paymentRequest})
      : subType = subtype,
        type = BlockTypes.STATE {
    if (subtype == BlockTypes.SEND || subtype == BlockTypes.RECEIVE) {
      this.sendAmount = balance;
    } else {
      this.balance = balance;
    }
  }

  /// Used to set balance after receiving previous balance info from server
  void setBalance(String previousBalance) {
    String? sendAmount = this.sendAmount;
    if (sendAmount == null) { return; }
    BigInt previous = BigInt.parse(previousBalance);
    if (this.subType == BlockTypes.SEND) {
      // Subtract sendAmount from previous balance
      // If given a 0 as sendAmount, this is a special case indicating a max send
      if (BigInt.parse(sendAmount) == BigInt.zero) {
        this.balance = "0";
      } else {
        this.balance = (previous - BigInt.parse(sendAmount)).toString();
      }
    } else if (this.subType == BlockTypes.RECEIVE) {
      // Add previous balance to sendAmount
      this.balance = (previous + BigInt.parse(sendAmount)).toString();
    }
  }

  /// Sign block with private key
  /// Returns signature if signed, null if this block is invalid and can't be signed
  Future<String?> sign(String privateKey) async {
    String? balance = this.balance;
    if (balance == null) { return null; }
    String hash = NanoBlocks.computeStateHash(
                      NanoAccountType.NANO,
                      this.account,
                      this.previous,
                      this.representative,
                      BigInt.parse(balance),
                      this.link
                  );
    this.hash = hash;
    this.signature = NanoSignatures.signBlock(hash, privateKey);
    return this.signature;
  }

  factory StateBlock.fromJson(Map<String, dynamic> json) => _$StateBlockFromJson(json);
  Map<String, dynamic> toJson() => _$StateBlockToJson(this);
}