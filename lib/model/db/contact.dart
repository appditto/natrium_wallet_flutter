import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:quiver/core.dart';

part 'contact.g.dart';

@JsonSerializable()
class Contact {
  @JsonKey(includeFromJson: false, includeToJson: false)
  int? id;
  @JsonKey(name:'name')
  String name;
  @JsonKey(name:'address')
  String address;
  @JsonKey(includeFromJson: false, includeToJson: false)
  String? monkeyPath;
  @JsonKey(includeFromJson: false, includeToJson: false)
  Widget? monkeyWidget;
  @JsonKey(includeFromJson: false, includeToJson: false)
  Widget? monkeyWidgetLarge;

  Contact({required this.name, required this.address, this.monkeyPath, int? id});

  factory Contact.fromJson(Map<String, dynamic> json) => _$ContactFromJson(json);
  Map<String, dynamic> toJson() => _$ContactToJson(this);

  bool operator ==(o) => o is Contact && o.name == name && o.address == address;
  int get hashCode => hash2(name.hashCode, address.hashCode);
}