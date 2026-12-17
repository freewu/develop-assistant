import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSubnetToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网划分工具', '按目标前缀把网段等分为多个子网。'),
  AppLanguage.zhHant: ToolText('子網劃分工具', '按目標前綴把網段等分為多個子網。'),
  AppLanguage.en: ToolText(
    'Subnet Splitter',
    'Split a network into equal subnets by target prefix.',
  ),
  AppLanguage.ja: ToolText(
    'サブネット分割ツール',
    '目標プレフィックスに従ってネットワークを均等なサブネットに分割します。',
  ),
  AppLanguage.es: ToolText(
    'Divisor de subredes',
    'Divide una red en subredes iguales según el prefijo objetivo.',
  ),
};
