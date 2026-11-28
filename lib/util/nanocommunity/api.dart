import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import 'package:natrium_wallet_flutter/service_locator.dart';
import 'package:natrium_wallet_flutter/util/sharedprefsutil.dart';
import 'package:natrium_wallet_flutter/util/nanocommunity/representative_node.dart';

class NanoCommunityAPI {
  static const String API_URL = 'https://nano.community/api';
  static const double minimumUptimePercent = 90;
  static const double scorePenaltyPerWeightPercent = 0.75;

  static Future<String?> getAndCacheAPIResponse() async {
    try {
      http.Response response =
          await http.get(Uri.parse(API_URL + '/representatives'));
      if (response.statusCode != 200) {
        return null;
      }
      String scoredRepresentatives = json.encode(
          _scoreOnlineRepresentatives(json.decode(response.body) as List));
      await sl
          .get<SharedPrefsUtil>()
          .setRepresentativesCache(scoredRepresentatives);
      return scoredRepresentatives;
    } catch (e) {
      sl.get<Logger>().w("Failed to fetch representatives: $e");
      return null;
    }
  }

  static Future<List<RepresentativeNode>?> getVerifiedNodes() async {
    String? scoredRepresentatives = await getAndCacheAPIResponse();
    if (scoredRepresentatives == null) {
      return null;
    }
    return _parseNodes(scoredRepresentatives);
  }

  static Future<List<RepresentativeNode>?> getCachedVerifiedNodes() async {
    String? cachedRepresentatives =
        await sl.get<SharedPrefsUtil>().getRepresentativesCache();
    if (cachedRepresentatives == null) {
      return null;
    }
    return _parseNodes(cachedRepresentatives);
  }

  static List<RepresentativeNode> _parseNodes(String scoredRepresentatives) {
    return (json.decode(scoredRepresentatives) as List)
        .map((e) => new RepresentativeNode.fromJson(e))
        .toList();
  }

  static List<Map<String, dynamic>> _scoreOnlineRepresentatives(
      List representatives) {
    List<Map<String, dynamic>> online = representatives
        .cast<Map<String, dynamic>>()
        .where(_isOnline)
        .toList();
    double onlineWeight =
        online.fold(0, (total, representative) => total + _weight(representative));
    if (onlineWeight <= 0) {
      return [];
    }
    List<Map<String, dynamic>> scored = [];
    for (Map<String, dynamic> representative in online) {
      double? uptimePercent = _uptimePercent(representative);
      if (uptimePercent == null || uptimePercent < minimumUptimePercent) {
        continue;
      }
      double weight = _weight(representative);
      scored.add({
        'account': representative['account'],
        'alias': representative['alias'],
        'votingweight': BigInt.from(weight).toString(),
        'uptime': uptimePercent,
        'score': _score(uptimePercent, weight / onlineWeight * 100),
      });
    }
    scored.sort(_byScoreThenLowestWeight);
    return scored;
  }

  static int _byScoreThenLowestWeight(
      Map<String, dynamic> a, Map<String, dynamic> b) {
    int byScore = (b['score'] as int).compareTo(a['score'] as int);
    if (byScore != 0) {
      return byScore;
    }
    return BigInt.parse(a['votingweight']).compareTo(BigInt.parse(b['votingweight']));
  }

  static bool _isOnline(Map<String, dynamic> representative) {
    num lastOnline = representative['last_online'] ?? 0;
    num lastOffline = representative['last_offline'] ?? 0;
    return lastOnline > lastOffline;
  }

  static double _weight(Map<String, dynamic> representative) {
    Map? accountMeta = representative['account_meta'];
    num? weight = accountMeta?['weight'];
    return weight?.toDouble() ?? 0;
  }

  static double? _uptimePercent(Map<String, dynamic> representative) {
    List hourlyIntervals = representative['uptime'] ?? [];
    if (hourlyIntervals.isEmpty) {
      return null;
    }
    num onlineHours = hourlyIntervals.fold(
        0, (total, interval) => total + (interval['online'] as num));
    return onlineHours / hourlyIntervals.length * 100;
  }

  static int _score(double uptimePercent, double weightPercent) {
    double uptimeScore = pow(uptimePercent, 4) / 1000000;
    double weightPenalty = weightPercent * scorePenaltyPerWeightPercent;
    return (uptimeScore - weightPenalty).round().clamp(0, 100);
  }
}
