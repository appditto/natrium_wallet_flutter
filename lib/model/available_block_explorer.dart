import 'package:flutter/material.dart';
import 'package:natrium_wallet_flutter/model/setting_item.dart';

// Stored by index: 0 was spynano (dead), 1 and 2 keep their old explorers
enum AvailableBlockExplorerEnum { NANOCOMMUNITY, NANEXPLORER, BLOCKLATTICE }

class AvailableBlockExplorer extends SettingSelectionItem {
  static const AvailableBlockExplorerEnum defaultExplorer =
      AvailableBlockExplorerEnum.NANOCOMMUNITY;

  AvailableBlockExplorerEnum explorer;

  AvailableBlockExplorer(this.explorer);

  factory AvailableBlockExplorer.fromIndex(int? index) {
    if (index == null ||
        index < 0 ||
        index >= AvailableBlockExplorerEnum.values.length) {
      return AvailableBlockExplorer(defaultExplorer);
    }
    return AvailableBlockExplorer(AvailableBlockExplorerEnum.values[index]);
  }

  String getDisplayName(BuildContext context) {
    switch (explorer) {
      case AvailableBlockExplorerEnum.NANOCOMMUNITY:
        return "nano.community";
      case AvailableBlockExplorerEnum.NANEXPLORER:
        return "nanexplorer.com";
      case AvailableBlockExplorerEnum.BLOCKLATTICE:
        return "blocklattice.io";
    }
  }

  String getBlockUrl(String hash) {
    switch (explorer) {
      case AvailableBlockExplorerEnum.NANOCOMMUNITY:
        return "https://nano.community/$hash";
      case AvailableBlockExplorerEnum.NANEXPLORER:
        return "https://nanexplorer.com/nano/block/$hash";
      case AvailableBlockExplorerEnum.BLOCKLATTICE:
        return "https://blocklattice.io/block/$hash";
    }
  }

  String getAccountUrl(String account) {
    switch (explorer) {
      case AvailableBlockExplorerEnum.NANOCOMMUNITY:
        return "https://nano.community/$account";
      case AvailableBlockExplorerEnum.NANEXPLORER:
        return "https://nanexplorer.com/nano/account/$account";
      case AvailableBlockExplorerEnum.BLOCKLATTICE:
        return "https://blocklattice.io/account/$account";
    }
  }

  int getIndex() {
    return explorer.index;
  }
}
