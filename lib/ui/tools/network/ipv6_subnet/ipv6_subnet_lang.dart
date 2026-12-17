import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpv6SubnetLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IPv6 子网计算器', '输入 IPv6 前缀，算子网并做压缩/展开。'),
  AppLanguage.zhHant: ToolText('IPv6 子網計算器', '輸入 IPv6 前綴，算子網並做壓縮/展開。'),
  AppLanguage.en: ToolText(
    'IPv6 Subnet Calculator',
    'Compute IPv6 subnets and convert between compressed and expanded forms.',
  ),
  AppLanguage.ja: ToolText(
    'IPv6 サブネット計算ツール',
    'IPv6 プレフィックスからサブネットを計算し、圧縮/展開表記を変換します。',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de subredes IPv6',
    'Calcula subredes IPv6 y convierte entre notación comprimida y expandida.',
  ),
};
