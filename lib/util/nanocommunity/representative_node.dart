import 'package:json_annotation/json_annotation.dart';

part 'representative_node.g.dart';

BigInt _toBigInt(v) {
  return BigInt.parse(v as String);
}

double _toDouble(v) {
  return (v as num).toDouble();
}

/// A representative scored from nano.community data
@JsonSerializable(createToJson: false)
class RepresentativeNode {
  @JsonKey(name: 'account')
  String account;

  @JsonKey(name: 'alias')
  String? alias;

  @JsonKey(name: 'votingweight', fromJson: _toBigInt)
  BigInt votingWeight;

  @JsonKey(name: 'uptime', fromJson: _toDouble)
  double uptime;

  @JsonKey(name: 'score')
  int score;

  RepresentativeNode(
      {required this.account,
      this.alias,
      required this.votingWeight,
      required this.uptime,
      required this.score});

  factory RepresentativeNode.fromJson(Map<String, dynamic> json) =>
      _$RepresentativeNodeFromJson(json);
}
