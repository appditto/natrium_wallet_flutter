import 'package:json_annotation/json_annotation.dart';
import 'package:natrium_wallet_flutter/network/model/request/actions.dart';
import 'package:natrium_wallet_flutter/network/model/base_request.dart';

part 'account_info_request.g.dart';

@JsonSerializable()
class AccountInfoRequest extends BaseRequest {
  @JsonKey(name:'action')
  String action;

  @JsonKey(name:'account')
  String account;


  AccountInfoRequest({String? action, required this.account})
      : action = Actions.INFO,
        super();

  factory AccountInfoRequest.fromJson(Map<String, dynamic> json) => _$AccountInfoRequestFromJson(json);
  Map<String, dynamic> toJson() => _$AccountInfoRequestToJson(this);
}