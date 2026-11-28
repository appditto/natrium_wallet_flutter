// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'representative_node.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepresentativeNode _$RepresentativeNodeFromJson(Map<String, dynamic> json) =>
    RepresentativeNode(
      account: json['account'] as String,
      alias: json['alias'] as String?,
      votingWeight: _toBigInt(json['votingweight']),
      uptime: _toDouble(json['uptime']),
      score: (json['score'] as num).toInt(),
    );
