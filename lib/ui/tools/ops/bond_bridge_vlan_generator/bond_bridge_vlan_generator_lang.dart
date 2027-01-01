import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kBondBridgeVlanGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        '网卡 Bond / Bridge / VLAN 配置生成器',
        '可视化生成 Linux 网卡绑定、网桥与 VLAN 配置，同步输出 nmcli、netplan、ifcfg 与 systemd-networkd 格式',
      ),
      AppLanguage.zhHant: ToolText(
        '網卡 Bond / Bridge / VLAN 設定產生器',
        '視覺化產生 Linux 網卡綁定、橋接與 VLAN 設定，同步輸出 nmcli、netplan、ifcfg 與 systemd-networkd 格式',
      ),
      AppLanguage.en: ToolText(
        'Bond / Bridge / VLAN config generator',
        'Visually generate Linux NIC bonding, bridge and VLAN configs with nmcli, netplan, ifcfg and systemd-networkd output',
      ),
      AppLanguage.ja: ToolText(
        'NIC Bond / Bridge / VLAN 設定ジェネレーター',
        'Linux の NIC ボンディング、ブリッジ、VLAN 設定を視覚的に生成し、nmcli・netplan・ifcfg・systemd-networkd 形式で出力します',
      ),
      AppLanguage.es: ToolText(
        'Generador de configuración Bond / Bridge / VLAN',
        'Genera visualmente configuraciones Linux de bonding, puente y VLAN con salida en nmcli, netplan, ifcfg y systemd-networkd',
      ),
    };
