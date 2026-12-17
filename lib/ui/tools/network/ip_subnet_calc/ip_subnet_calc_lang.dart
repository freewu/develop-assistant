import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpSubnetCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 子网计算器', '输入 IP 与掩码（或 CIDR），即时计算网络地址、广播地址、子网掩码、通配符掩码与可用主机范围。'),
  AppLanguage.zhHant: ToolText('IP 子網路計算器', '輸入 IP 與遮罩（或 CIDR），即時計算網路位址、廣播位址、子網路遮罩、萬用字元遮罩與可用主機範圍。'),
  AppLanguage.en: ToolText(
    'IP Subnet Calculator',
    'Enter an IP and mask (or CIDR) to instantly compute the network, broadcast, mask, wildcard mask and usable host range.',
  ),
  AppLanguage.ja: ToolText(
    'IP サブネット計算ツール',
    'IP アドレスとマスク（または CIDR）を入力すると、ネットワーク・ブロードキャスト・マスク・ワイルドカード・利用可能ホスト範囲を即時計算。',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de subredes IP',
    'Introduce una IP y máscara (o CIDR) para calcular red, difusión, máscara, comodín y rango de hosts usables.',
  ),
};
